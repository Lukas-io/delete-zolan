---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 39; asks A2; gaps E9
---

# [Backend] Wrong current PIN returns 409, other wrong credentials return 400 or 401

## Kind

Bug

## Summary

`PATCH /user/transaction-pin` answers `409` when the current PIN is wrong. A wrong current password on `PATCH /auth/password` answers `401`, and validation problems answer `400`. `409` normally means a conflict with stored state, so the app cannot treat it as a wrong credential without special cases.

## Where

- Endpoint: `PATCH /api/v1/user/transaction-pin`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

A change PIN call with a wrong `currentPin` (#0192):

```http
PATCH /api/v1/user/transaction-pin
Authorization: Bearer [redacted]
```

```json
{ "currentPin": "[redacted]", "newPin": "[redacted]" }
```

## What came back

`409` (#0192):

```json
{ "success": false, "message": "Current PIN is incorrect." }
```

For comparison, a wrong current password returns `401` with "Current password is incorrect." (#0197). A new PIN equal to the current one returns `400 "Validation failed"` with `errors: [{ "field": "newPin", "message": "New PIN must be different from current PIN" }]` (#0194).

## What we expected

A wrong current PIN answers `401` (wrong credential) or `400`, the same as the wrong current password. If `409` is intended, tell us what the conflict is.

## Why it matters for the app

Change PIN. Minor. The app can map `409` on this one call to a wrong PIN message, but any shared error handling that treats `409` as a duplicate would show the wrong text.

## Proof

Calls #0192 to #0194, #0197.

Full requests and responses: docs/api/log/

## What we need from backend

1. A fix: use the same status for a wrong PIN as for a wrong password.
2. An answer: is `409` on purpose here?
