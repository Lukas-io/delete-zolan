# [Backend] GET /kora/banks returns 500

- Kind: Bug
- Labels: backend, bug
- Gap ids: E2
- Status: draft (not filed)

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

Send flow, bank picker. Workaround exists: `GET /transfer/institutions?country_iso_code=NG` returns 169 Nigerian institutions (#0080, #0154). We would like to know which of the two lists is the one to use.

## Proof

Call #0090. For comparison, #0080 (works) and #0135 (`POST /kora/banks/resolve`, validates normally).

Full requests and responses: docs/api/log/

## What we need from backend

1. Fix the 500, or tell us the endpoint is retired.
2. Tell us which list the app should use for the bank picker: `/kora/banks` or `/transfer/institutions`.
