# [Backend] What are the fields of POST /transfer/quote and /transfer/recipients?

- Kind: Question
- Labels: backend, question
- Gap ids: M3
- Status: draft (not filed)

## Kind

Question

## Summary

We cannot build the send flow because we could not work out the request bodies of `POST /transfer/quote` and `POST /transfer/recipients`. The server only answers "Invalid input", and does not say which fields or values are allowed.

## Where

- Endpoint: `POST /api/v1/transfer/quote`, `POST /api/v1/transfer/recipients`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/transfer/recipients
Authorization: Bearer [redacted]
```

```json
{ "payeeType": "BANK" }
```

Other attempts (all `400`):

| Call | Endpoint | Body |
|---|---|---|
| #0105 | recipients | `{}` |
| #0106 | recipients | `{ "payeeType": "zzz" }` |
| #0108, #0109 | recipients | `payeeType` `INDIVIDUAL`, `individual` |
| #0111, #0115 | recipients | `payeeType` `bank_account`, `bank_account_number` |
| #0113, #0114 | recipients | `payeeType` `BUSINESS`, `PERSONAL` |
| #0112 | recipients | `type`, `name`, `institutionId`, `accountNumber`, `currency`, `countryIsoCode` (guesses) |
| #0104, #0152, #0153 | quote | (bodies as logged) |
| #0107 | quote | `{ "amount": -1, "currency": "zzz", "type": "zzz" }` |

## What came back

Recipients, every time (#0110):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "payeeType", "message": "Invalid input" } ] }
```

Quote (#0107):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "", "message": "Invalid input" } ] }
```

We also know `POST /transfer` takes `quoteId` and `transactionPin` (#0116), and that `GET /transfer/institutions` lists banks (#0080).

## What we expected

A validation error that lists the allowed `payeeType` values and the fields for each, or documentation that does.

## Why it matters for the app

Send flow: add a recipient, get a quote, confirm. Blocks the flow. We cannot map the screens to the API without these fields.

## Proof

Calls #0104 to #0116, #0152, #0153. Full requests and responses: docs/api/log/

## What we need from backend

1. The allowed `payeeType` values, and the required and optional fields for each (bank account, and any other type).
2. The request body of `POST /transfer/quote`, and the shape of its response.
3. How the recipient from `/transfer/recipients` links to the quote and to `POST /transfer` (which ids go where).
4. Whether the bank to use comes from `/transfer/institutions` or `/kora/banks` (the second one currently returns 500).
