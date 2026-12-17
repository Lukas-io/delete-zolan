---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 24; asks A56; gaps E16
---

# [Backend] Login tells anyone whether an email has an account

## Kind

Bug

## Summary

`POST /auth/verify` answers `404` for an email with no account and `401` for a known email with a wrong password. Anyone can use this to find out which emails are customers. Password reset gives the same answer in both cases, so the care is already there in one place.

## Where

- Endpoint: `POST /api/v1/auth/verify`, `POST /api/v1/auth/password-reset/request`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

Login with an email that has no account (#0260):

```http
POST /api/v1/auth/verify
```

```json
{ "email": "nobody-here-1116@fldubai.com", "password": "[redacted]" }
```

## What came back

| Call | Case | Status | Message |
|---|---|---|---|
| #0260 | Login, unknown email | 404 | `No account found with this email.` |
| #0155 | Login, known email, wrong password | 401 | `Password is incorrect.` |
| #0261 | Password reset, unknown email | 200 | `If an account exists with this email, a reset code has been sent.` |
| #0267 | Password reset, known email | 200 | `If an account exists with this email, a reset code has been sent.` |
| #0262 | Register, known email | 409 | `An account with this email already exists.` (`EMAIL_ALREADY_EXISTS`) |

Register reveals it by design, because it has to refuse a repeated email.

## What we expected

Login gives one answer for both cases, for example `401` with "Email or password is incorrect". This would match the care taken in password reset.

## Why it matters for the app

Log in screen copy and error handling. A fintech app usually must not confirm which emails are customers. This is minor for building the screen. It is a product and security decision.

## Proof

Calls #0155, #0260, #0261, #0262 and #0267.

Full requests and responses: docs/api/log/

## What we need from backend

1. Is this intended?
2. If not, one message and one status for both cases on login.
