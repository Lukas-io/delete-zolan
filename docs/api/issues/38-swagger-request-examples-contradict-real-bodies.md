# [Backend] Swagger request examples contradict the real request bodies

- Kind: Docs
- Labels: backend, documentation
- Gap ids: D6
- Status: draft (not filed)

## Kind

Docs

## Summary

Swagger's request body examples are generic placeholders, and several are wrong for the route. They list fields the server does not accept and miss the ones it needs. We cannot use them to build a request.

## Where

- Endpoint: Swagger page of the staging server, for example `POST /api/v1/kyc/tier-1/sessions` and `POST /api/v1/kyc/phone/otp`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

An empty body to each route, to read the real fields (#0170, #0173):

```http
POST /api/v1/kyc/tier-1/sessions
```

```json
{}
```

## What came back

`400` for each, listing what the server wants (#0173):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "nin", "message": "Invalid input: expected string, received undefined" }, { "field": "consentGranted", "message": "Invalid input: expected true" } ] }
```

| Route | Swagger example shows | Server wants |
|---|---|---|
| `POST /kyc/tier-1/sessions` | `firstName`, `lastName`, `dateOfBirth`, `address` | `nin`, `consentGranted: true` |
| `POST /kyc/phone/otp` | `email`, `code` | `phone` (#0170) |

The same four example fields (`firstName`, `lastName`, `dateOfBirth`, `address`) are also used on many other routes, for example `/kyc/draft`, `/kyc/tier-3/business`, `/kyc/tier-3/people` and the retry call. Other routes show "Replace with fields accepted by this endpoint", and some show nothing. `POST /china-payments/execute` shows `amount`, `currency` and `reference`, and the server asks for `sourceAccountId`, `paymentPurpose` and more (#0124).

## What we expected

Each route's example (or schema) to match the fields the route validates. The operation text says the exact shape is "enforced by the Zod validation attached to the route", so the real schema exists in the code.

## Why it matters for the app

Every flow. Workaround exists: send an empty body and read the validation errors, which is what we did for most routes. But that cannot show optional fields, allowed values, or the shape of a success response.

## Proof

Calls #0170, #0173, #0124, and the spec file (`api-docs.json`). Full requests and responses: docs/api/log/

## What we need from backend

1. Generate the request schema in Swagger from the same validation schemas the routes use, so the two cannot differ.
2. As a start, fix the examples for the routes above, and the ones that are placeholders.
3. If that is not planned soon, send us the schema file or a list of fields per route.

See draft 21 for the other Swagger problems (empty responses, wrong auth marks, error shape).
