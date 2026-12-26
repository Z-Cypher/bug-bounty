# Attribution

Everything in this repo is written from scratch for my own use. No text is copied from another repo, blog or book.

Where the structure and the naming come from:

- **OWASP Web Security Testing Guide v4.2** - the test names, category names and test IDs follow WSTG v4.2 (SQL injection is WSTG-INPV-05, IDOR is WSTG-ATHZ-04), and every bug class in `02-logic-bugs.md` and `03-technical-bugs.md` names the tests it covers. The section numbering here is my own hunt order, not the guide's. WSTG is published by OWASP under CC BY-SA 4.0. I use its vocabulary so my notes and reports line up with a standard everybody in this industry recognises. https://wstg.owasp.org/v4.2/
- **OWASP API Security Top 10 (2023)** - used for how the API part is grouped (BOLA, broken auth, mass assignment, and so on). https://owasp.org/API-Security/
- **PortSwigger Web Security Academy** - the labs I point at when a topic needs practice. https://portswigger.net/web-security
- **HackTricks** and **PayloadsAllTheThings** - the payload sources I actually use. Where a payload shape comes from one of them, the credit is theirs. https://book.hacktricks.wiki/ and https://github.com/swisskyrepo/PayloadsAllTheThings
- **ProjectDiscovery tool docs** (subfinder, httpx, nuclei, katana, naabu) - for the recon command shapes. https://docs.projectdiscovery.io/

No licence is claimed over anyone else's work. If a line here ever looks like it came from somewhere else, that's my mistake and it should be replaced with a link instead.

## License

This repository is public under CC BY-SA 4.0 ([LICENSE](LICENSE)), because the test and category names come from WSTG, which is CC BY-SA 4.0. All the text is mine; the license matches the guide the structure is taken from rather than a more permissive one I cannot grant over OWASP's numbering.

What is not covered by that license: the material linked above keeps its own terms. WSTG v4.2 and the OWASP API Security Top 10 are CC BY-SA 4.0, HackTricks and PayloadsAllTheThings carry their own licenses, and the tool documentation belongs to its authors. A link is not a copy: if you paste their text into your notes, their license travels with that text, not this one.
