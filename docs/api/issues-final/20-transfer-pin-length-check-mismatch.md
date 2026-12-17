---
kind: Bug
priority: normal
side: both
area: send
sources: old drafts 07; asks A2; gaps E6
---

# [Backend] POST /transfer accepts a 4 character PIN, PINs are 6 digits

## Kind

Bug

## Summary

`POST /transfer` validates `transactionPin` as "at least 4 characters". Every other PIN call (`POST` and `PATCH /user/transaction-pin`) requires exactly 6 digits. The two checks disagree.

## Where

- Endpoint: `POST /api/v1/transfer`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/transfer
Authorization: Bearer [redacted]
```

```json
{ "quoteId": "zzz", "transactionPin": "[redacted]" }
```

The PIN here was shorter than four characters, and the quote id was invalid on purpose so that no money could move.

## What came back

`400` (#0120):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "quoteId", "message": "Invalid UUID" }, { "field": "transactionPin", "message": "Too small: expected string to have >=4 characters" } ] }
```

For comparison, `PATCH /user/transaction-pin` (#0141):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "currentPin", "message": "PIN must be exactly 6 digits" }, { "field": "newPin", "message": "PIN must be exactly 6 digits" } ] }
```

Also `POST /user/transaction-pin` (#0036): `"PIN must be exactly 6 digits"`.

## What we expected

`POST /transfer` rejects a PIN that is not exactly 6 digits with the same message as the other PIN calls.

## Why it matters for the app

Send flow, PIN step. Minor: the app only accepts 6 digits in its keypad, so the wrong length never reaches the server. We do not know whether a 4 or 5 character value would be treated as a wrong PIN or accepted, and did not test it with a real quote.

## Proof

Calls #0036, #0120, #0141. Full requests and responses: docs/api/log/

## What we need from backend

1. Confirm that the PIN is always exactly 6 digits.
2. Make the length check on `POST /transfer` match.
