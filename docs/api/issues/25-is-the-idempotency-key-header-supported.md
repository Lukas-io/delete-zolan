# [Backend] Is the Idempotency-Key header supported?

- Kind: Question
- Labels: backend, question
- Gap ids: E18
- Status: draft (not filed)

## Kind

Question

## Summary

We sent the same `POST /china-payments/beneficiaries` request twice with the same `Idempotency-Key` header. It created two rows with two different ids. So either the header is not supported on this route, or it is not supported at all. We need to know how money calls are protected against a repeated request.

## Where

- Endpoint: `POST /api/v1/china-payments/beneficiaries` (tried). `POST /api/v1/transfer`, `POST /api/v1/conversions`, `POST /api/v1/china-payments/execute` (the question is about these).
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

The same request, twice (#0297, #0298):

```http
POST /api/v1/china-payments/beneficiaries
Authorization: Bearer [redacted]
Idempotency-Key: 5f0c1d1e-1116-4a00-9000-000000000002
```

```json
{ "recipientType": "WECHATPAY", "firstName": "Idem", "lastName": "Potent", "accountIdentifier": "wx_idem_1116", "accountIdType": "USERNAME", "recipientRelationship": "SELF" }
```

## What came back

Both calls answered `201` with a different id:

```json
{ "success": true, "message": "China beneficiary created", "data": { "id": "cmwizhkqi000w0xpky25cr6p1", "recipientType": "WECHATPAY" } }
```

```json
{ "success": true, "message": "China beneficiary created", "data": { "id": "cmwizhlae000x0xpke2rejd26", "recipientType": "WECHATPAY" } }
```

We removed both rows again (#0299, #0300).

## What we expected

A repeat with the same key returns the first result again, or a clear error. No second row.

## Why it matters for the app

On a weak connection the app retries a request whose answer was lost. For send, convert and China payment calls a retry must never move money twice. This blocks the flow for money calls until answered.

## Proof

Calls #0297 to #0300.

Full requests and responses: docs/api/log/

## What we need from backend

1. Do `POST /transfer`, `POST /conversions` and `POST /china-payments/execute` protect against a repeated request, and how (a header, the `quoteId` being single use, something else)?
2. If a header, its name and how long a key is remembered.
3. What does the server answer on the repeat (the first result again, or an error)?
