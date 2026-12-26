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
