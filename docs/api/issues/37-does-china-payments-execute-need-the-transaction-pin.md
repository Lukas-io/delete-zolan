# [Backend] Does POST /china-payments/execute need the transaction PIN?

- Kind: Question
- Labels: backend, question
- Gap ids: M7, M2
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) asks for the transaction PIN before a payout ("Enter your PIN to approve transaction"). `POST /transfer` takes a `transactionPin`. `POST /china-payments/execute` lists no PIN field. Is the PIN checked on China payments, and where?

## Where

- Endpoint: `POST /api/v1/china-payments/execute`, `POST /api/v1/transfer`, `POST /api/v1/conversions`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

An empty body (#0124) and a body of invalid values (#0132), to read the field list:

```http
POST /api/v1/china-payments/execute
```

```json
{}
```

## What came back

`400` (#0124). The fields the validator asks for, and no PIN:

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "sourceAccountId" }, { "field": "paymentPurpose" }, { "field": "recipientType" }, { "field": "url" }, { "field": "publicId" }, { "field": "originalFilename" }, { "field": "mimeType" }, { "field": "bytes" } ] }
```

Later calls added `recipientAmountCny` (#0132 to #0134). For comparison, `POST /transfer` takes `quoteId` and `transactionPin` (#0116), and `POST /conversions` takes `quoteId`, `fromAccountId` and `toAccountId` and no PIN (#0117 to #0119).

## What we expected

A clear rule for which money calls need the PIN. The design asks for it on Payout and on Convert.

## Why it matters for the app

Payout, Review, Enter your PIN, and Convert. If the PIN is not sent to the server, the app can only check it on the phone, which is not a real check. A stolen session could move money without the PIN. No workaround without a server side PIN check.

## Proof

Calls #0116, #0117 to #0119, #0124, #0132 to #0134. Full requests and responses: docs/api/log/

## What we need from backend

1. Does `POST /china-payments/execute` need the PIN? If yes, which field name, and is it a bug that it is not in the validator? If no, how is the payout protected?
2. Does `POST /conversions` need the PIN (same question, GAPS M2)?
3. Is there a PIN check call the app can run before a money step (verify the PIN, return OK or not)?
4. Which other money calls need the PIN (fund, withdraw, beneficiary changes)?
5. What does a wrong PIN return on these calls? We saw `409` on a PIN change (GAPS E9) and want one consistent answer.

See also draft 07 for the PIN length check on `POST /transfer`.
