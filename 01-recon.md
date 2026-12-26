## 0. Recon

Everything below is mapping, not hunting. Do the whole of it before you start on the bug classes: the map decides where the hunt goes, and most good findings come from a host nobody remembered.

**The 20-minute pass.** When you only have time for the basics, this is the order:

```bash
subfinder -d example.com -all -recursive -silent > domains.txt         # collect subdomains
cat domains.txt | httpx -td -title -sc -silent > live.domains.txt      # filter live hosts
awk '{print $1}' live.domains.txt > live-urls.txt                      # hosts only, for the tools below
cat live-urls.txt | katana -silent | grep '\.js$' | sort -u > js.txt   # JS files
cat live-urls.txt | waybackurls | sort -u > urls.txt                   # old URLs
# then start hacking
```

The rest of this section is that pass done properly.

### 0.1 Map the company

Knowing what the company is before hunting it. Half the good findings come from a host nobody remembered.

- [ ] List the features that hold data: teams, billing, exports, integrations, sharing, API keys. Then the marketing site, docs, pricing, changelog
- [ ] List the brands: old names, regional names, product names. Each is a domain and often a forgotten app
- [ ] Find the acquisitions in their newsroom, then their old domains and apps. Migrations leave old SSO, old APIs, old buckets
- [ ] Read the status, trust and careers pages for vendor names, internal services and the stack
- [ ] Read the developer docs for API versions, auth model, webhooks. That is the spec for what you attack
- [ ] Read the help centre for flows you would never find by clicking: bulk import, SSO setup, data export

**Hit looks like** A list of surfaces, not a company profile: apps, API versions, integrations, exports, admin tools. Acquisitions and old brands are where neglected apps live, and neglected apps are where the bugs are.

**Proof to save** Ten plain lines in the note: product, URL, what it does, needs an account, how it authenticates.

### 0.2 Subdomains

Hostnames without touching the target. Quiet, and usually enough to start.

- [ ] Run several sources and merge them. No single tool has the whole picture
- [ ] Add what the tools miss: `chaos -d example.com`, urlscan.io `domain:example.com`, Shodan `hostname:example.com`, Censys certificates, VirusTotal `/domains`, their GitHub repos
- [ ] Resolve everything, keeping CNAMEs
- [ ] Eyeball the names: `dev-`, `staging-`, `admin-`, `jenkins`, `gitlab`, `vpn`, `old-`, `beta-`, `api-v1`. Those go first
- [ ] Feed every new host back through resolution and probing

```bash
subfinder -d example.com -all -silent > subs1.txt
amass enum -passive -d example.com -o subs2.txt
assetfinder --subs-only example.com > subs3.txt
cat subs1.txt subs2.txt subs3.txt | sort -u > subs-all.txt
dnsx -l subs-all.txt -a -cname -resp -silent -o resolved.txt
```

**Hit looks like** Volume is not coverage: 400 hosts on one CDN page are noise, 40 different apps are a hunt. Naming patterns are the find (`api-<region>` means the other regions exist), and old environments are weaker.

**Proof to save** `subs-all.txt`, `resolved.txt`, and a shortlist of ten hosts that look like separate apps.

### 0.3 DNS and certificates

The biggest hostname list for free. Certificate transparency is the best single source.

- [ ] Certificate transparency for the domain, then the org view (`?O=Example+Inc`) for their other domains
- [ ] Read every DNS record type. TXT is the interesting one: SPF names the mail provider, `_dmarc` shows policy, verification records name SaaS vendors
- [ ] Try a zone transfer. Nearly always refused, one command
- [ ] Passive DNS: SecurityTrails, VirusTotal, DNSDumpster, ViewDNS. Each free tier sees different history
- [ ] Follow CNAME chains. A CNAME to a third party is a takeover candidate

```bash
curl -s "https://crt.sh/?q=%25.example.com&output=json" \
  | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u > crtsh.txt
sort -u crtsh.txt subs-all.txt -o subs-all.txt   # fold certificates into the 0.2 list

dig +short example.com ANY
dig +short _dmarc.example.com TXT
dig +short example.com TXT | grep -i 'spf\|verify'

for ns in $(dig +short NS example.com); do dig axfr example.com @$ns; done
```

**Hit looks like** Wildcards lie: if `*.example.com` resolves to one IP, every random subdomain "exists". Old certificates name hosts retired in 2019 that sometimes still answer.

**Proof to save** `hosts.txt`, `cnames.txt`, and the vendor list from TXT records.

### 0.4 ASN and IP space

Hosts with no DNS name, and where the infrastructure really lives.

- [ ] Find the ASN on `bgp.he.net` or from a mail server
- [ ] Get the prefixes for that ASN: `bgp.he.net/AS12345#_prefixes`
- [ ] Reverse DNS on the ranges. PTR records name internal services
- [ ] Shodan and Censys by netblock (Shodan `net:203.0.113.0/24`, Censys `host.ip:203.0.113.0/24`) for ports, banners and certs, without sending a packet
- [ ] Pivot on TLS and favicon: `ssl:"example.com"` finds hosts whose cert names the domain even when DNS does not
- [ ] If the ranges are AWS, Azure or GCP, stop and use cert and org searches instead

```bash
whois -h whois.cymru.com " -v 203.0.113.10"
whois -h whois.radb.net -- '-i origin AS12345'
for ip in $(prips 203.0.113.0/24); do dig +short -x $ip; done
```

**Hit looks like** A self-hosted range holding VPN, mail and old portals. Most targets are cloud, so this is a 20-minute step.

**Proof to save** `ips.txt`, `netblocks.txt` marked self-hosted or cloud, dated Shodan searches. Never scan a whole netblock: other companies live in shared ranges.

### 0.5 Google and GitHub dorking

What the company published by accident. Highest-value passive step after subdomains.

- [ ] Google and Bing for files, admin paths, directory listings, keys
- [ ] GitHub code search, org first then the domain string
- [ ] Read their public repos for internal hostnames, staging URLs, test credentials, CI configs, Terraform with bucket names. Check gists and wikis too
- [ ] Grep.app and Sourcegraph for the domain string in public code, including forks
- [ ] Search a unique error string from their app. It finds other deployments and forum posts with stack traces
- [ ] Check Google's cache for deleted admin pages

```
site:example.com -www
site:example.com ext:env OR ext:sql OR ext:log OR ext:bak
site:example.com inurl:admin OR inurl:debug OR inurl:staging
site:example.com intitle:"index of"
site:example.com "api_key" OR "apikey" OR "secret"

org:example-org filename:.env
org:example-org "password" OR "secret" OR "token"
"example.com" "Authorization: Bearer"
```

**Hit looks like** A leaked key is a finding only if it is live and in scope: test with one read (`whoami`), never a write, then report and stop using it. A leaked hostname is a lead. Check the commit date.

**Proof to save** The result or commit URL with the date, and for a live key the request, the response proving access, and the scope.

### 0.6 Archive and old URLs

Endpoints that still work but nobody remembers.

- [ ] Wayback for the whole domain
- [ ] Add `gau` and `waybackurls`, then merge
- [ ] Filter for the interesting shapes: parameters, `.js`, `.json`, `.env`, `.bak`, `api`, `v1`, `internal`, `admin`, `debug`
- [ ] Read old JavaScript. A 2020 bundle may call endpoints still live and long gone from the UI
- [ ] Try the retired API versions. `/api/v1` from an old mobile app often still answers, with weaker auth
- [ ] Diff an old page against the current one. Removed features often keep live endpoints

```bash
curl -s "http://web.archive.org/cdx/search/cdx?url=*.example.com&output=text&fl=original&collapse=urlkey" \
  | sort -u > wayback.txt

gau --threads 5 example.com > gau.txt
waybackurls example.com > wb.txt
cat gau.txt wb.txt wayback.txt | sort -u > urls-all.txt

grep -E '\?|=' urls-all.txt | sort -u > urls-params.txt
grep -Ei '\.(js|json|xml|env|bak|old|zip|sql|log)$' urls-all.txt
grep -Ei 'api|v1|v2|internal|admin|debug|test' urls-all.txt
```

**Hit looks like** Old endpoints with old auth: `/api/v1/user?id=` from 2019 may predate the check `/api/v2` has. Deprecated is not dead.

**Proof to save** `urls-params.txt`, kept for the whole engagement. It feeds parameter mining and `gf`.

### 0.7 Fingerprinting

What runs on each host, because the stack decides which bug classes are worth your time.

- [ ] Probe everything with titles, tech and status
- [ ] Read the headers: `Server`, `X-Powered-By`, `Via`, `CF-Ray`, `X-Vercel-Id`, `X-Amz-Cf-Id`
- [ ] Favicon hash, then Shodan `http.favicon.hash:<hash>`
- [ ] TLS fields: issuer, SAN list, org. Censys `host.dns.names:example.com`, Shodan `ssl:example.com`
- [ ] Default files: `/robots.txt`, `/sitemap.xml`, `/.well-known/security.txt`, `/404`. Framework error pages name the framework
- [ ] Product paths: `/actuator`, `/wp-login.php`, `/graphql`, `/api/swagger.json`, `/_next/`, `/server-status`
- [ ] Test for a WAF with one bad request (`/?x=<script>`) and read the response shape

```bash
httpx -l resolved.txt -title -tech-detect -status-code -web-server -cdn -silent -o probed.txt

# favicon hash, then search it on Shodan
python3 -c "
import mmh3, requests, codecs
r = requests.get('https://example.com/favicon.ico')
print(mmh3.hash(codecs.encode(r.content, 'base64')))"
```

**Hit looks like** Tech detection is a hint: a reverse proxy hides the real stack. A WAF changes how you test, not whether you test. The same app on another host is a different target.

**Proof to save** One line per host: URL, status, title, tech, WAF, screenshot, and a tag (`login`, `api`, `admin`, `docs`, `static`).

### 0.8 Leaks and secrets

Data exposed by mistake. Fastest path to a high-severity finding and the easiest to get wrong.

- [ ] Guess bucket names and check them
- [ ] Check pastes and forums: Pastebin, GitHub gists, Stack Overflow configs
- [ ] Check public documents: PDFs with metadata, public Notion pages, Trello boards, Google Docs
- [ ] Check job posts and support tickets for internal dashboards, keys in attachments, hostnames in stack traces
- [ ] Check packages: Docker Hub images, npm packages with config baked in, Postman collections
- [ ] Check open services on hosts tied to the target: Elasticsearch, Kibana, Jenkins, Grafana, MinIO

```bash
for name in example example-com example-assets example-backups example-dev; do
  for suffix in "" "-prod" "-dev" "-backup" "-static" "-media"; do
    curl -s -o /dev/null -w "%{http_code} $name$suffix\n" "https://$name$suffix.s3.amazonaws.com/"
  done
done
```

`200` with `ListBucketResult` is a public listing, `403` exists but closed, `NoSuchBucket` is a takeover question.

**Hit looks like** A public listing, a live key, an open dashboard. Verify with the smallest possible read: one object, one index, one document, then stop. Downloading a bucket turns a finding into an incident.

**Proof to save** URL, timestamp, HTTP status, screenshot with values blurred, one line on the data. Tie ownership through the cert, CNAME, their JS or the contents.

### 0.9 Subdomain brute force and permutation

Finding the hosts passive sources missed: dev, staging, regional, internal tools.

- [ ] Check for a wildcard first. If `randomstring123.example.com` resolves, every result is a lie
- [ ] Brute force once with a good list
- [ ] Permute the hosts you already have. This beats any wordlist because it uses their naming: `api.example.com` becomes `api-dev`, `api-staging`, `api2`, `api-internal`, `api-admin`
- [ ] Resolve with CNAMEs kept, then drop the noise: one IP and one title across 200 hosts is not 200 apps

```bash
dig +short randomstring123.example.com
puredns bruteforce wordlist.txt example.com -r resolvers.txt -w found.txt
cat resolved-hosts.txt | alterx -silent | dnsx -silent -a -resp
dnsx -l all-candidates.txt -a -cname -resp -silent -o resolved.txt
```

**Hit looks like** Staging and dev, built for convenience: no WAF, debug on, test data, weak auth. Twenty variants written by hand beat a wordlist.

**Proof to save** New hosts in the master list with the source noted (passive, brute, permutation).

### 0.10 Probing and screenshots

Turning hostnames into a map you can look at.

- [ ] Probe both schemes and the usual ports
- [ ] Screenshot everything that answers
- [ ] Sort by what it looks like: login, admin panel, default page, docs, API JSON, error page, parked domain
- [ ] Read titles in bulk. Duplicates are one app, outliers are interesting
- [ ] Note redirects. To `/login` means an app, to another domain means a third party or a takeover
- [ ] Flag basic auth (401 with `WWW-Authenticate`) and catch-alls (200 with the same 300 bytes everywhere)

```bash
httpx -l resolved.txt -ports 80,443,8080,8443,8000,3000 -title -tech-detect \
  -status-code -content-length -web-server -location -silent -o probed.txt
cat probed.txt | awk '{print $1}' > live-urls.txt
gowitness scan file -f live-urls.txt --screenshot-path ./shots
```

**Hit looks like** The screenshot is the fastest filter. Content length clusters are one default page; the host at 84,000 bytes is an app. A 403 is a target, not a dead end.

**Proof to save** `probed.txt`, the screenshots, and one inventory row per live app with a tag and a priority.

### 0.11 Content discovery

Paths the app does not link: admin panels, backups, old API versions, debug endpoints, configs.

- [ ] Read what it gives free: `/robots.txt`, `/sitemap.xml`, `/crossdomain.xml`, `/.well-known/security.txt`
- [ ] Fuzz directories, filtering the catch-all size (taken from a random path first)
- [ ] Try the extensions that matter: `.bak`, `.old`, `.zip`, `.sql`, `.env`, `.git/HEAD`, `.svn/entries`, `swagger.json`, `openapi.json`
- [ ] Fuzz vhosts. A `Host` header for an internal name can land on a different app
- [ ] Look for the docs: `/api/docs`, `/swagger`, `/redoc`, `/graphiql`, `/actuator`, `/health`, `/metrics`
- [ ] Recurse one level into listings and interesting 403s, no deeper

```bash
ffuf -u https://example.com/FUZZ -w wordlist.txt -mc 200,204,301,302,401,403 -fs 1234 -t 40
ffuf -u https://203.0.113.10 -H "Host: FUZZ.example.com" -w vhosts.txt -fs 4242
```

**Hit looks like** `backup.zip` or `db.sql` in the webroot is critical: check minimally, report immediately. A 403 on `/admin` is a lead: test whether the check is real (`/admin/`, `/admin//`, case, headers).

**Proof to save** A list of paths with status and size, tagged, added to the note as leads.

### 0.12 Port scanning

Services the web app hides. The easiest way to cause an incident, so slowly.

- [ ] Only scan IPs already tied to the target by DNS, cert or banner. Never a provider netblock
- [ ] Top ports first, then the full range on one host
- [ ] Read banners, do not attack them. An open 6379 with `redis_version` tells the story; you do not need to write a key
- [ ] Check the usual exposed services: Elasticsearch 9200, Kibana 5601, Jenkins 8080, Grafana 3000, Redis 6379, Mongo 27017, MinIO 9000, Docker 2375, Solr 8983
- [ ] Check TLS on odd ports. HTTPS on 8443 with a valid cert for the domain is their estate
- [ ] Record what answered and stop. No brute force on SSH or RDP

```bash
naabu -host app.example.com -top-ports 1000 -rate 200 -silent
nmap -sV -Pn -p- --min-rate 300 --max-retries 1 app.example.com
```

**Hit looks like** An open port is context, not a vulnerability. `3306` is a finding only if it accepts a connection and leaks something.

**Proof to save** Port, service, banner, screenshot of the response, never of data behind it. Check the rules first: some programs forbid scanning.

### 0.13 JavaScript

The frontend knows every endpoint, parameter and sometimes every secret.

- [ ] Collect the JS files
- [ ] Extract paths and hosts (`LinkFinder`, `jsluice`, `xnLinkFinder` beat grep)
- [ ] Grep the words that pay: `apiKey`, `token`, `secret`, `client_id`, `redirect_uri`, `internal`, `admin`, `graphql`, `firebase`, `s3`, `bucket`
- [ ] Try the source map. `app.js.map` gives the original source with comments
- [ ] Read the auth logic: where the token lives, how refresh works, which headers are added
- [ ] Read old bundles from the archive, and watch the network tab while you click

```bash
katana -u https://app.example.com -jc -d 3 -silent | grep '\.js$' | sort -u > js-files.txt
cat js-files.txt | while read u; do curl -s "$u"; done > all.js
grep -oE '"/[a-zA-Z0-9_./-]{2,}"' all.js | sort -u > paths.txt
grep -oE 'https?://[a-zA-Z0-9._/-]+' all.js | sort -u > hosts.txt
curl -s -o /dev/null -w "%{http_code}\n" https://app.example.com/static/js/main.js.map
```

**Hit looks like** An endpoint in JS is a lead: whether it checks auth is what you test. A hardcoded key is usually a public key (Stripe publishable, Firebase, Maps), so check before reporting.

**Proof to save** `paths.txt`, `hosts.txt`, params per endpoint, and the interesting greps with context.

### 0.14 Parameters

Params the UI never shows. Hidden params are where mass assignment, IDOR and debug behaviour live.

- [ ] Collect URLs with parameters
- [ ] Mine per endpoint, with a wordlist built from every key in their JSON bodies
- [ ] Try the boring ones by hand: `admin`, `debug`, `test`, `internal`, `role`, `is_admin`, `verified`, `id`, `user_id`, `account_id`, `fields`, `include`, `expand`, `callback`, `redirect`, `url`, `next`
- [ ] Sort URLs by bug class
- [ ] Compare responses. A param that changes body, headers or timing is doing something
- [ ] Add fields to JSON bodies and watch for them coming back
- [ ] Try the mobile app's params. Same API, more fields

```bash
cat urls-all.txt | grep '=' | sort -u > with-params.txt
arjun -u https://app.example.com/api/user -m GET,POST -w params.txt
cat with-params.txt | gf ssrf | sort -u
cat with-params.txt | gf redirect | sort -u
cat with-params.txt | gf sqli | sort -u
cat with-params.txt | gf xss | sort -u
```

**Hit looks like** One parameter at a time. A reflected param is a place to test XSS, not XSS. `is_admin=true` in a profile update is the classic mass assignment find.

**Proof to save** Per endpoint: the params that changed something, the request that showed it, what changed.

### 0.15 Crawling

One deduped, normalised list of every URL. Everything downstream runs off it.

- [ ] Crawl logged in. Unauthenticated crawling misses most of the app
- [ ] Crawl SPAs headless (`katana -headless`, Playwright), because many apps render routes in JS
- [ ] Merge every source
- [ ] Normalise: strip session ids, sort query params, lowercase hosts. Otherwise one endpoint looks like 400
- [ ] Group by path shape, replacing ids with `{id}`, to see the real endpoint count
- [ ] Mark the interesting ones: `=`, `.json`, `/api/`, `upload`, `export`, `invite`, `admin`, `debug`, `redirect`

```bash
katana -u https://app.example.com -jc -d 4 -kf all \
  -H "Cookie: session=..." -silent -o crawled.txt
cat crawled.txt gau.txt wayback.txt js-paths.txt | sed 's/#.*//' | sort -u > urls-final.txt
```

**Hit looks like** 20,000 URLs is usually 200 endpoints. Authenticated crawling is the whole difference, and old URLs often still answer.

**Proof to save** `urls-final.txt` and a grouped `endpoints.txt`.

### 0.16 API recon

Every API version and the exact shape of its requests. Most API bugs come from comparing versions.

- [ ] Read the docs. They list params the UI never uses, and that list is the attack surface
- [ ] Pull the spec
- [ ] Compare versions. `/api/v1/users/1` and `/api/v2/users/1` as two different users. Old versions often lack the check the new one added
- [ ] Watch the mobile app. It calls endpoints and fields the web app never uses
- [ ] Walk the methods: `OPTIONS`, then `GET`, `POST`, `PUT`, `PATCH`, `DELETE`. Some skip the auth middleware
- [ ] Change the content type. JSON, form, XML: a different parser means different validation
- [ ] Read the errors. Inconsistent error shapes leak stack traces and internal names

```bash
for p in swagger.json openapi.json api-docs v2/api-docs api/swagger.json; do
  curl -s -o /dev/null -w "%{http_code} $p\n" "https://api.example.com/$p"
done
```

**Hit looks like** Version drift: `/v1` deprecated but live, no rate limit, no authorization check. An exposed spec is low on its own.

**Proof to save** An endpoint list per version with the params each accepts and the auth each requires.

### 0.17 Attack surface inventory

Recon turned into a ranked list, so the next session starts with a decision.

| Column | What goes in it |
|---|---|
| Asset | host or app or API, one per row |
| Type | web, api, mobile, cloud, infra |
| Tech | framework, server, auth provider |
| Auth needed | none, user, admin, unknown |
| Feature | the one feature that makes it interesting |
| Why interesting | one short sentence, in your words |
| Priority | 1 (hunt now) to 3 (later) |
| Status | not looked, looking, dead end, finding |
| Last touched | date |
| Note | one line on what happened |

- [ ] Rank by: data behind a login over a public page, money over everything, new features over old, complex over simple, admin and internal over customer facing, old forgotten apps over shiny ones
- [ ] Work top down. Do not open row 12 while row 1 is unfinished
- [ ] Update status every session, with one line on what was tested

**Hit looks like** Top five rows all dead ends is your signal to drop the target. Five hundred rows means you will never open it.

**Proof to save** The sheet, capped at five priority-1 rows.

### 0.18 Recon checklist

- [ ] Scope copied exactly into the note, with the date
- [ ] Exclusions read twice, especially bug types
- [ ] Rewards table and out-of-scope bug list read
- [ ] Response time and payout history checked
- [ ] Rules of engagement read: headers required, scanning allowed?
- [ ] Two accounts created, labelled A and B
- [ ] Password manager entries saved, nothing in the note
- [ ] Burp scope set to in-scope hosts only
- [ ] crt.sh for the domain and the org
- [ ] Passive subdomains from three sources, merged
- [ ] Resolved, CNAMEs kept
- [ ] Probed with titles, tech, status, screenshots
- [ ] Wayback and gau URLs pulled, deduped
- [ ] JS collected, endpoints extracted
- [ ] API spec looked for (`swagger.json`, `/api-docs`, GraphQL)
- [ ] Features listed: what creates, shows, shares, exports, pays
- [ ] Role model understood
- [ ] Tenancy model understood: orgs, workspaces, teams
- [ ] Inventory sheet filled with the top ten assets and priorities
- [ ] Interesting hosts shortlisted, ten or fewer

