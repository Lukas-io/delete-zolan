# [Backend] Most errors carry no machine-readable code

- Kind: Bug
- Labels: backend, bug
- Gap ids: E9, E10, E11
- Status: draft (not filed)

## Kind

Bug

## Summary

Only two errors in the API carry a `code`: `KYC_TIER_REQUIRED` and `EMAIL_ALREADY_EXISTS`. Every other error has a sentence only, so the app would have to match on wording. Three cases are worse: a wrong PIN is `409`, a wrong password is `401`, and every dead refresh token says "Token reuse detected. All sessions have been revoked."

## Where

- Endpoint: all of `/api/v1`. Examples below.
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

A request that returns a code (#0168):

```http
POST /api/v1/paystack/virtual-account
Authorization: Bearer [redacted]
```

```json
{ "consent": true }
```

## What came back

Two codes exist. #0168, `403`, `KYC_TIER_REQUIRED`:

```json
{ "success": false, "message": "Complete Tier 1 verification before requesting a virtual account.", "code": "KYC_TIER_REQUIRED" }
```

#0262, `409`, `EMAIL_ALREADY_EXISTS` (register with an email that is already used; #0263 answers the same):

```json
{ "success": false, "message": "An account with this email already exists.", "code": "EMAIL_ALREADY_EXISTS" }
```

Every other error has a message only:

| Call | Case | Status | Message |
|---|---|---|---|
| #0192 | Wrong current PIN | 409 | `Current PIN is incorrect.` |
| #0197 | Wrong current password | 401 | `Current password is incorrect.` |
| #0160 | Expired access token | 401 | `Invalid or expired token` |
| #0235 | Access token after logout | 401 | `Token has been revoked` |
| #0180 | Wrong login code | 400 | `Invalid code. Please try again.` |
| #0260 | Login, unknown email | 404 | `No account found with this email.` |
| #0167 | No KYC, provision account | 403 | `KYC verification required to provision accounts` |

Refresh with a token that was ended by a normal logout (#0240), by logout-all (#0245) or by a password reset (#0210) always answers `401`:

```json
{ "success": false, "message": "Token reuse detected. All sessions have been revoked." }
```

## What we expected

Every error has a stable `code` (for example `PIN_INCORRECT`, `PASSWORD_INCORRECT`, `TOKEN_EXPIRED`, `TOKEN_REVOKED`, `SESSION_ENDED`, `TOKEN_REUSE_DETECTED`, `KYC_TIER_REQUIRED`, `EMAIL_ALREADY_EXISTS`), and a wrong PIN uses the same family of status as a wrong password. A normally ended session is told apart from a real reuse alarm.

## Why it matters for the app

Login, session restore, PIN entry, and every screen that shows an error. The app must decide between "sign the user out", "ask for the PIN again" and "show a message". Today it would have to compare text, which breaks when wording changes. Workaround exists but is fragile.

## Proof

Calls #0155, #0160, #0167, #0168, #0179, #0180, #0192, #0197, #0210, #0235, #0240, #0245, #0260, #0262, #0263.

Full requests and responses: docs/api/log/

## What we need from backend

1. A stable `code` string on every error response, next to `message`, as `KYC_TIER_REQUIRED` and `EMAIL_ALREADY_EXISTS` already have.
2. The full list of codes, beyond the two that exist (`KYC_TIER_REQUIRED`, `EMAIL_ALREADY_EXISTS`), with the status each one returns (including expired session, suspended account, wrong PIN, PIN locked, if those exist).
3. A separate code for a refresh token that is merely ended (logout, reset) and one for real reuse. If a wrong PIN is meant to be `409`, say so.
