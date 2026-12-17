---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 21, 38; gaps D1, D2, D3, D5, D6
---

# [Backend] Swagger does not match the API: empty responses, wrong auth marks, no login, wrong errors, wrong request examples

## Kind

Bug

## Summary

The Swagger page differs from what the API does in five ways. Every response is `data: {}`, public endpoints are marked as needing a token, the login endpoint is not named, the error shape (`code`, `details`) is not the one the API returns, and several request examples are generic placeholders that contradict the real bodies.

## Where

- Endpoint: Swagger page of the staging server, and `POST /api/v1/auth/register`, `POST /api/v1/auth/verify`, `POST /api/v1/kyc/tier-1/sessions`, `POST /api/v1/kyc/phone/otp`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

`POST /api/v1/auth/register` with `{}` and no token (#0005).

## What came back

`400` from the validator, not `401` (#0005, trimmed):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "email", "message": "Invalid input: expected string, received undefined" } ] }
```

Login is `POST /auth/verify` with `{ email, password }` (#0006, #0156). It answers `requiresTwoFactor: true` and an emailed code, then `POST /auth/verify-otp` returns the tokens (#0157).

| Id | Swagger says | The API does |
|---|---|---|
| D1 | Every response is `data: {}`, request bodies are loose examples | Responses have real fields (for example `accessToken`, `quoteId`, `portfolioTotals`) |
| D2 | `register` and other public calls need a bearer token | `register` works with no token (#0005) |
| D3 | No login endpoint is named | `/auth/verify` and `/auth/verify-otp` are the login |
| D5 | Errors carry `code` and `details` | Validation errors carry `errors: [{ field, message }]`, no `code` (#0005). One refusal has `code` (#0168). |
| D6 | The `POST /kyc/tier-1/sessions` example shows `firstName`, `lastName`, `dateOfBirth` and `address`. The `POST /kyc/phone/otp` example shows `email` and `code`. | The server wants `nin` and `consentGranted` (#0173), and `phone` (#0170). |

The Swagger observations come from reading the page. They are not in the call log.

## What we expected

Swagger that matches the real requests and responses, so mobile does not have to find them by trial.

## Why it matters for the app

Every flow. The app was built from the real calls, not the docs. Workaround exists: we keep our own reference in docs/api/ENDPOINTS.md. It costs time and can go stale.

## Proof

Calls #0005, #0006, #0156, #0157, #0168, #0170, #0173, and the spec file `api-docs.json`.

## What we need from backend

1. Response schemas for each endpoint, not `data: {}`.
2. Correct security marks: public endpoints (register, verify, verify-otp, verify-email, resend-otp, refresh, password reset) without a token.
3. A named login flow: `verify` then `verify-otp`, with the `requiresTwoFactor: false` shortcut.
4. Request schemas generated from the same validation the routes use, so the two cannot differ.
5. The real error shape, plus the list of error codes once they exist (see issue 32).
