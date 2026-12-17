---
kind: Bug
priority: high
side: both
area: wallets
sources: old drafts 03; asks A23; gaps E3, M4
---

# [Backend] GET /account/transactions returns 500 for some type and status values

## Kind

Bug

## Summary

`GET /account/transactions` answers 500 for `type=TRANSFER`, `type=DEPOSIT`, and for any unknown `type` or `status`. `type=CONVERSION` and the two `status` values we tried work. Invalid values for `limit` and `currency` are accepted without an error.

## Where

- Endpoint: `GET /api/v1/account/transactions`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`). The account has no transactions.

## What we sent

```http
GET /api/v1/account/transactions?type=TRANSFER
Authorization: Bearer [redacted]
```

Other attempts:

| Call | Query | Status |
|---|---|---|
| #0054 | `type=zzz` | 500 |
| #0055 | `status=zzz` | 500 |
| #0059 | `type=TRANSFER` | 500 |
| #0061 | `type=DEPOSIT` | 500 |
| #0060 | `type=CONVERSION` | 200 |
| #0057, #0058 | `status=COMPLETED`, `status=PENDING` | 200 |
| #0053 | `limit=abc` | 200 |
| #0056 | `currency=zzz` | 200 |
| #0279 | `limit=0` | 200, empty list |
| #0280 | `limit=-5` | 200, empty list |
| #0281 | `limit=100000` | 200, empty list |
| #0282 | `cursor=not-a-real-cursor` | 200, empty list |

## What came back

For `type=TRANSFER` (#0059):

```json
{ "success": false, "message": "Internal server error" }
```

For `type=CONVERSION` (#0060), shown for contrast:

```json
{ "success": true, "message": "Success", "data": { "transactions": [], "nextCursor": null } }
```

## What we expected

A `400` with `errors: [{ field, message }]` for a value that is not allowed, never a 500. `TRANSFER` and `DEPOSIT` should either work or be rejected with a message. A bad `limit` or `currency` should also be rejected, or the docs should say they are ignored.

## Why it matters for the app

Transactions list and its filter chips. Workaround exists: the app can send only values it knows work, but it does not know the full list of allowed `type` and `status` values.

## Proof

Calls #0053 to #0061, and #0279 to #0282 (`limit` of 0, -5 and 100000 and a made-up `cursor`, all answered 200 with an empty list). (#0050 combines `limit=abc` with bad `type`, `status` and `currency`; it also returns 500.)

Full requests and responses: docs/api/log/

## What we need from backend

1. Fix the 500s and return a validation error for unknown values.
2. The full list of allowed `type` and `status` values, and whether `TRANSFER` and `DEPOSIT` are real types.
3. The allowed range for `limit` and whether `currency` filters the list. Our test account has no transactions, so we could not see either one take effect.
