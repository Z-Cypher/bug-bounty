> Testing a scoped client engagement instead of a bounty program? Read [pentest](https://github.com/Z-Cypher/pentest): the same tests arranged as an engagement, with scope, evidence and a report.
>
> This repo is the bug bounty method: pick a target, hunt every class of bug on it, prove impact, write it up.

# Bug bounty methodology

The method I work, in the order I work it: pick a target, map it, hunt every class of bug on it, prove the impact, write it up.

The numbers are the hunt. **0** is recon, **1 to 3** are the logic bugs, **4 to 24** are the technical bugs, then judging the finding and reporting it. Every numbered section opens with a checklist you can tick mid-hunt, then the detail you need, then what to save as proof. The bug sections (1 to 24) also give the usual severity; recon and the process files do not, because a recon step or a report template has no severity of its own.

## How to use this

- Work the numbers in order on a new target. Do not open 14 while 2 is still untested.
- Each checklist line is one concrete test. If you cannot say what request you would send, you are not ready to test it.
- The proof line under each section is the minimum a report needs. Save it when you find it, not later.
- Nothing here names a program, a target or a finding. Keep it that way in your own notes.
- Each bug class names the OWASP WSTG v4.2 tests it covers (SQL injection is WSTG-INPV-05, IDOR is WSTG-ATHZ-04), so a section here lines up with the guide's own terms. Four classes have no v4.2 test and say so in place: race conditions, 2FA, JWT and mass assignment. The numbering here is my hunt order, not the guide's. WSTG v4.2 is CC BY-SA 4.0. All text is original. Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## Files

Read them in the order of the numbers. The file number is the reading order; the section numbers inside are the hunt.

| File | Covers |
| --- | --- |
| [00-before-you-start.md](00-before-you-start.md) | Picking a target, rules of use, notes and tracking, lab and tooling, the hunt loop, the first 20 minutes on a new app, learning loop, time and energy, what to learn next, working with other hunters |
| [01-recon.md](01-recon.md) | **0. Recon.** Mapping the company, subdomains, DNS and certificates, ASN and IP space, dorking, archive and old URLs, fingerprinting, leaks and secrets, brute force and permutation, probing and screenshots, content discovery, port scanning, JavaScript, parameters, crawling, API recon, attack surface inventory, recon checklist |
| [02-logic-bugs.md](02-logic-bugs.md) | **1.** Information disclosure · **2.** IDORs · **3.** Business logic |
| [03-technical-bugs.md](03-technical-bugs.md) | **4.** Open redirect · **5.** HTML injection · **6.** CSRF · **7.** Clickjacking · **8.** File upload · **9.** XSS · **10.** SQL injection · **11.** Local file include · **12.** CORS · **13.** Host header attacks · **14.** SSRF · **15.** Race conditions · **16.** 2FA · **17.** JWT · **18.** Authentication flows · **19.** Sessions and cookies · **20.** Command injection and SSTI · **21.** XXE and deserialisation · **22.** Request smuggling · **23.** Mass assignment · **24.** GraphQL |
| [04-judge-the-finding.md](04-judge-the-finding.md) | Proving impact, chaining bugs, safe testing limits, false positives, not a bug |
| [05-reporting.md](05-reporting.md) | Report anatomy, titles and summaries, evidence and PoCs, impact and severity, the triage conversation, after the report |
| [06-templates.md](06-templates.md) | Report template, target note template, recon sheet, lessons file |
| [07-checklists.md](07-checklists.md) | Per-endpoint checklist, quick wins, payload cheatsheet, tool commands |

Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## One file version

[METHODOLOGY.md](METHODOLOGY.md) is the whole methodology in a single file. It is generated from the numbered files above, not written by hand: change a numbered file, run `bash build-methodology.sh`, and commit both. Read the numbered files if you want it in order; use the single file if you want to search it or take it with you. If the two ever disagree, the numbered files are the current one.
