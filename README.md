# Bug bounty methodology

The method I work, in the order I work it: pick a target, map it, hunt every class of bug on it, prove the impact, write it up.

The numbers are the hunt. **0** is recon, **1 to 3** are the logic bugs, **4 to 24** are the technical bugs, then judging the finding and reporting it. Every section opens with a checklist you can tick mid-hunt, then the detail you need, then what to save as proof and the usual severity.

## How to use this

- Work the numbers in order on a new target. Do not open 14 while 2 is still untested.
- Each checklist line is one concrete test. If you cannot say what request you would send, you are not ready to test it.
- The proof line under each section is the minimum a report needs. Save it when you find it, not later.
- Nothing here names a program, a target or a finding. Keep it that way in your own notes.
- Test names and IDs follow OWASP WSTG v4.2 (INPV-05 is SQL injection, ATHZ-04 is IDOR), so your notes and reports line up with the guide. Structure and test IDs come from WSTG v4.2 (CC BY-SA 4.0). All text is original. Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## Files

| File | Covers |
| --- | --- |
| [before-you-start.md](before-you-start.md) | Picking a target, rules of use, notes and tracking, lab and tooling, the hunt loop, the first 20 minutes on a new app, learning loop, time and energy, what to learn next, working with other hunters |
| [recon.md](recon.md) | **0. Recon.** Mapping the company, subdomains, DNS and certificates, ASN and IP space, dorking, archive and old URLs, fingerprinting, leaks and secrets, brute force and permutation, probing and screenshots, content discovery, port scanning, JavaScript, parameters, crawling, API recon, attack surface inventory, recon checklist |
| [logic-bugs.md](logic-bugs.md) | **1.** Information disclosure · **2.** IDORs · **3.** Business logic |
| [technical-bugs.md](technical-bugs.md) | **4.** Open redirect · **5.** HTML injection · **6.** CSRF · **7.** Clickjacking · **8.** File upload · **9.** XSS · **10.** SQL injection · **11.** Local file include · **12.** CORS · **13.** Host header attacks · **14.** SSRF · **15.** Race conditions · **16.** 2FA · **17.** JWT · **18.** Authentication flows · **19.** Sessions and cookies · **20.** Command injection and SSTI · **21.** XXE and deserialisation · **22.** Request smuggling · **23.** Mass assignment · **24.** GraphQL |
| [judge-the-finding.md](judge-the-finding.md) | Proving impact, chaining bugs, safe testing limits, false positives, not a bug |
| [reporting.md](reporting.md) | Report anatomy, titles and summaries, evidence and PoCs, impact and severity, the triage conversation, after the report |
| [templates.md](templates.md) | Report template, target note template, recon sheet |
| [checklists.md](checklists.md) | Per-endpoint checklist, quick wins, payload cheatsheet, tool commands |

Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

For the complete methodology in one file, see [METHODOLOGY.md](METHODOLOGY.md).
