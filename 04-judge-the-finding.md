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

