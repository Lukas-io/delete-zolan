---
kind: Bug
priority: high
side: both
area: rates
sources: old drafts 06; asks A8; gaps E5
---

# [Backend] Conversion estimate and quote give different rates for one request

## Kind

Bug

## Summary

For NGN to CNY and the same amount, `GET /conversions/estimate` returned a rate of `0.00449741` and `GET /conversions/quote` returned `0.00465441`. The estimate was about 3.4 percent lower, within minutes of the quote.

## Where

- Endpoint: `GET /api/v1/conversions/estimate` and `GET /api/v1/conversions/quote`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

Both calls with the same query and header:

```http
GET /api/v1/conversions/estimate?from=NGN&to=CNY&amount=100000
GET /api/v1/conversions/quote?from=NGN&to=CNY&amount=100000
Authorization: Bearer [redacted]
```

`GET /conversions/rate?from=NGN&to=CNY` was also called (#0066).

## What came back

Estimate, `200` (#0072):

```json
{ "success": true, "message": "Success", "data": { "quoteId": null, "from": "NGN", "to": "CNY", "fromAmount": "100000.00000000", "feeAmount": "0.00000000", "totalAmount": "100000.00000000", "netFromAmount": "100000.00000000", "toAmount": "449.74100000", "rate": "0.00449741", "expiresAt": null } }
```

Quote, `200` (#0073):

```json
{ "success": true, "message": "Success", "data": { "quoteId": "[uuid]", "from": "NGN", "to": "CNY", "fromAmount": "100000.00000000", "feeAmount": "0.00000000", "totalAmount": "100000.00000000", "netFromAmount": "100000.00000000", "toAmount": "465.44100000", "rate": "0.00465441", "expiresAt": "2026-11-16T07:57:40.585Z" } }
```

`GET /conversions/rate` returned `"rate": 0.00465441` (#0066), the same as the quote.

## What we expected

The estimate and the quote use the same rate source, or the docs say how they differ (for example a margin on the estimate).

## Why it matters for the app

Convert screen. The user sees an amount while typing (estimate) and then a different amount on the confirm step (quote). Workaround exists: show only the quote and the rate call, never the estimate.

## Proof

Calls #0066, #0072, #0073. Full requests and responses: docs/api/log/

## What we need from backend

1. Which of the two numbers is the one the user will actually get.
2. A fix, or a written reason for the difference, so the app can show it.
