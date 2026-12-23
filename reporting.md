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

