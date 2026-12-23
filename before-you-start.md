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

