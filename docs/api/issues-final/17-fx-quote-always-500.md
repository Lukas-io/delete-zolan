---
kind: Bug
priority: high
side: both
area: rates
sources: old drafts 01; asks A32; gaps E1
---

# [Backend] GET /transfer/fx-quote always returns 500

## Kind

Bug

## Summary

`GET /transfer/fx-quote` answers `500 Internal server error` for every request we tried, with no query and with five different sets of query names. It never reaches validation, so we cannot tell what it expects.

## Where

- Endpoint: `GET /api/v1/transfer/fx-quote`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
GET /api/v1/transfer/fx-quote?from=NGN&to=USD&amount=100000
Authorization: Bearer [redacted]
```

Other attempts (same header, same result):

| Call | Query | Status |
|---|---|---|
| #0076 | none | 500 |
| #0082 | `sourceCurrency=NGN&targetCurrency=USD&amount=100000` | 500 |
| #0083 | `currency=USD&amount=1000` | 500 |
| #0084 | `source_currency=NGN&destination_currency=USD&amount=100000` | 500 |
| #0085 | `from_currency=NGN&to_currency=USD&from_amount=100000` | 500 |

## What came back

Status `500`, the same body every time (#0081):

```json
{ "success": false, "message": "Internal server error" }
```

## What we expected

A `200` with a quote, or a `400` that names the required query fields. A bad request should never be a 500.

## Why it matters for the app

Send flow, where the user sees an exchange amount before confirming. Workaround exists: `GET /transfer/rates` returns a list of rates (#0031), but it gives no quote for a specific amount.

## Proof

Calls #0076, #0081 to #0085.

Full requests and responses: docs/api/log/

## What we need from backend

1. Fix the 500.
2. Tell us the query fields this endpoint takes and what the success response looks like.
