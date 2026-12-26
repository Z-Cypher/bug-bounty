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
2. **Dorking** finds what they published: `site:example.com ext:env OR ext:sql OR ext:log OR ext:bak`, `intitle:"index of"`, and the GitHub side `org:example-org filename:.env`. Details in [0.5](01-recon.md#05-google-and-github-dorking).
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

