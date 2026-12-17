---
kind: Bug
priority: normal
side: both
area: wallets
sources: old drafts 02; asks A26; gaps E2, S104
---

# [Backend] GET /kora/banks returns 500

## Kind

Bug

## Summary

`GET /kora/banks` answers `500 Internal server error` with no query. The sibling call `POST /kora/banks/resolve` works and validates input.

## Where

- Endpoint: `GET /api/v1/kora/banks`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
GET /api/v1/kora/banks
Authorization: Bearer [redacted]
```

No query string and no body. We did not try query parameters because we do not know any.

## What came back

Status `500` (#0090):

```json
{ "success": false, "message": "Internal server error" }
```

## What we expected

A `200` with a list of banks, or a `400` that names a required query field.

## Why it matters for the app

Bank picker. Workaround exists: `GET /paystack/banks` serves 280 banks (#0091), and `GET /transfer/institutions?country_iso_code=NG` returns 169 Nigerian institutions (#0080, #0154). The app can use those, so this is a crash to fix, not a blocker.

## Proof

Call #0090. For comparison, #0080 (works) and #0135 (`POST /kora/banks/resolve`, validates normally).

Full requests and responses: docs/api/log/

## What we need from backend

1. Fix the 500, or tell us the endpoint is retired.

