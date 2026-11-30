# [Backend] Convert rate lock: 60 seconds in the design, 30 minutes from the server

- Kind: Question
- Labels: backend, question
- Gap ids: M5
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) shows a "60 second timer" on the Convert rate. `GET /conversions/quote` returns an `expiresAt` 30 minutes out. Which one is the truth?

## Where

- Endpoint: `GET /api/v1/conversions/quote`, `POST /api/v1/conversions`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

```http
GET /api/v1/conversions/quote?from=NGN&to=CNY&amount=100000
```

## What came back

`200` (#0073, trimmed). The call was made at 07:27:40 UTC and `expiresAt` is 07:57:40 UTC, so the quote lives 30 minutes.

```json
{ "success": true, "data": { "quoteId": "[uuid]", "from": "NGN", "to": "CNY", "fromAmount": "100000.00000000", "toAmount": "465.44100000", "rate": "0.00465441", "feeAmount": "0.00000000", "expiresAt": "2026-11-16T07:57:40.585Z" } }
```

`POST /conversions` takes `quoteId`, `fromAccountId` and `toAccountId`. We never got a success response from it, so we do not know if an old but unexpired quote is accepted.

## What we expected

The design's rate lock and the server's quote life to agree, or to know which side owns the timer.

## Why it matters for the app

Convert, rate and confirm. Workaround exists: the app counts 60 seconds itself and asks for a new quote when it ends. That works if the server accepts any unexpired quote. It is wrong if the user is told "60 seconds" and the server honours the rate for much longer, or the other way round.

## Proof

Call #0073. Full requests and responses: docs/api/log/

## What we need from backend

1. How long is a quote valid: what is the intended time (we measured 30 minutes)?
2. Can the quote life be 60 seconds, to match the design? Or should the app count 60 seconds and fetch a new quote?
3. If a user confirms with a quote that the app has already replaced, does `POST /conversions` accept the old `quoteId` until `expiresAt`?
4. What does the server return for an expired quote (status, `code`)?
5. The estimate and the quote gave different rates for one request (see draft 06). Which rate does the user get at confirm?
