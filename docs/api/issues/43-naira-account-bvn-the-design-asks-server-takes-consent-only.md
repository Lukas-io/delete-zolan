# [Backend] Naira account: the design asks for a BVN, the server takes consent only

- Kind: Question
- Labels: backend, question
- Gap ids: F9
- Status: draft (not filed)

## Kind

Question

## Summary

The new design's naira account screen has an "Enter your BVN" step. `POST /paystack/virtual-account` takes only `consent: true` and needs tier 1. We need to know if a BVN is collected somewhere else (for example in tier 1) or if the server will take it here.

## Where

- Endpoint: `POST /api/v1/paystack/virtual-account`, `POST /api/v1/account/provision`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

An empty body (#0166), then consent only (#0168):

```http
POST /api/v1/paystack/virtual-account
Authorization: Bearer [redacted]
```

```json
{ "consent": true }
```

## What came back

Empty body, `400` (#0166):

```json
{ "success": false, "message": "Validation failed", "errors": [{ "field": "consent", "message": "Invalid input: expected true" }] }
```

Consent only, `403` (#0168):

```json
{ "success": false, "message": "Complete Tier 1 verification before requesting a virtual account.", "code": "KYC_TIER_REQUIRED" }
```

We never got past the tier check, so we do not know if the account call reads a BVN later.

## What we expected

A clear answer on where the BVN goes: tier 1 (with the NIN), this call, or not needed.

## Why it matters for the app

Add money with a naira account, Home. Workaround exists: the app can leave the BVN step out if the server does not use it, but the design still shows it.

## Proof

Calls #0166, #0168.

Full requests and responses: docs/api/log/

## What we need from backend

1. An answer: does a naira virtual account need a BVN? If yes, which call takes it and what is the field name?
2. An answer: is the BVN checked at tier 1 (see draft 20)?
3. A decision: if no BVN is needed, tell the designer to drop the step.
