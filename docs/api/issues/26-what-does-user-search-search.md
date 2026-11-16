# [Backend] What does GET /user/search search?

- Kind: Question
- Labels: backend, question
- Gap ids: S7
- Status: draft (not filed)

## Kind

Question

## Summary

Every search we tried on `GET /user/search` returned an empty list. We tried username, email, the `@zolan.com` alias and first name, all for an account that exists and has finished onboarding. We do not know what the endpoint matches, so we cannot build "send to a Zolan user".

## Where

- Endpoint: `GET /api/v1/user/search`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`). The searched account has finished onboarding but has no KYC.

## What we sent

```http
GET /api/v1/user/search?q=Adaeze
Authorization: Bearer [redacted]
```

All attempts:

| Call | Query | Status | Result |
|---|---|---|---|
| #0100 | no `q` | 400 | `q is required` |
| #0101 | `q=adaimports` | 200 | empty list |
| #0103 | `q=a` | 200 | empty list |
| #0275 | `q=adaimports101` (exact username) | 200 | empty list |
| #0276 | `q=adaimports1116@fldubai.com` (email) | 200 | empty list |
| #0277 | `q=adaimports101@zolan.com` (alias) | 200 | empty list |
| #0278 | `q=Adaeze` (first name) | 200 | empty list |

## What came back

#0278, `200`:

```json
{ "success": true, "message": "Success", "data": [] }
```

## What we expected

The account to be found by at least its exact username. Or an answer that says why it is hidden.

## Why it matters for the app

Sending to another Zolan user by username. Without a working search the app cannot show a recipient before money is sent.

## Proof

Calls #0100, #0101, #0103 and #0275 to #0278.

Full requests and responses: docs/api/log/

## What we need from backend

1. Which fields does `q` match, and is it exact or partial?
2. Which users can be found (only verified ones)?
3. The shape of one result.
