# [Backend] Swagger: empty responses, wrong auth marks, no login, wrong errors

- Kind: Docs
- Labels: backend, documentation
- Gap ids: D1, D2, D3, D5
- Status: draft (not filed)

## Kind

Docs

## Summary

The Swagger page differs from what the API does in four ways. Every response is `data: {}`, public endpoints are marked as needing a token, the login endpoint is not named, and the error shape (`code`, `details`) is not the one the API returns.

## Where

- Endpoint: Swagger page of the staging server, and `POST /api/v1/auth/register`, `POST /api/v1/auth/verify`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: not applicable (public calls)

## What we sent

```http
POST /api/v1/auth/register
```

```json
{}
```

No token. (#0005)

## What came back

`400` from the validator, not `401` (#0005, trimmed):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "email", "message": "Invalid input: expected string, received undefined" }, { "field": "firstName", "message": "Invalid input: expected string, received undefined" } ] }
```

Login is `POST /auth/verify` with `{ email, password }` (#0006, #0156). It answers `requiresTwoFactor: true` and an emailed code, then `POST /auth/verify-otp` returns the tokens (#0157).

| Id | Swagger says | The API does |
|---|---|---|
| D1 | Every response is `data: {}`, request bodies are loose examples | Responses have real fields (for example `accessToken`, `quoteId`, `portfolioTotals`) |
| D2 | `register` and other public calls need a bearer token | `register` works with no token (#0005) |
| D3 | No login endpoint is named | `/auth/verify` and `/auth/verify-otp` are the login |
| D5 | Errors carry `code` and `details` | Validation errors carry `errors: [{ field, message }]`, no `code` (#0005). One refusal has `code` (#0168). |

The Swagger observations come from reading the page; they are not in the call log.

## What we expected

Swagger that matches the real requests and responses, so mobile does not have to find them by trial.

## Why it matters for the app

Every flow. The app was built from the real calls, not the docs. Workaround exists: we keep our own reference in docs/api/ENDPOINTS.md. It costs time and can go stale.

## Proof

Calls #0005, #0006, #0156, #0157, #0168. Full requests and responses: docs/api/log/

## What we need from backend

1. Response schemas for each endpoint, not `data: {}`.
2. Correct security marks: public endpoints (register, verify, verify-otp, verify-email, resend-otp, refresh, password reset) without a token.
3. A named login flow: `verify` then `verify-otp`, with the `requiresTwoFactor: false` shortcut.
4. The real error shape, plus the list of error codes once they exist (see the error code issue).
