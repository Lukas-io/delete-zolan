---
kind: Question
priority: normal
side: both
area: auth
sources: old drafts 14; asks A1; gaps S96, F6, S97
---

# [Backend] Sessions and login: token lifetimes, emailed code, PIN unlock

## Kind

Question

## Summary

We need to know how long a session may live and what the server expects from the phone. We also need the server to confirm that unlocking with a PIN on the phone is acceptable. Login always asks for an emailed code unless the user turned it off, refresh, rotate, logout and logout-all exist, and the other problems we found are filed as separate bugs.

## Where

- Endpoint: `POST /auth/verify`, `POST /auth/verify-otp`, `POST /auth/refresh`, `PATCH /auth/password`, `PATCH /user/security/two-factor`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/auth/verify
```

```json
{ "email": "adaimports1116@fldubai.com", "password": "[redacted]" }
```

## What came back

`200`, no tokens, a code was emailed (#0156):

```json
{ "success": true, "message": "Verification code sent.", "data": { "requiresTwoFactor": true, "challengeId": "[uuid]", "resendAvailableIn": 60 } }
```

Only `POST /auth/verify-otp` with that code returns tokens (#0157). The access token is a JWT valid 15 minutes. The refresh token is opaque and is replaced on every refresh (#0158). We do not know how long a refresh token lives.

What else we saw:

| Call | Finding |
|---|---|
| #0200 to #0202 | The user can turn the emailed code off with `PATCH /user/security/two-factor` (needs password). Then `/auth/verify` returns tokens directly. |
| #0198, #0199 | After a password change, the old access token and old refresh token still work. |
| #0208 to #0211 | After a password reset, the old refresh token answers "Token reuse detected. All sessions have been revoked." (#0210), but the old access token still works (#0209, #0211). |
| #0006, #0158 | There is no call that logs in or unlocks with a PIN. The only PIN calls are set, status and change for the transaction PIN. |

## What we expected

Clear rules we can build on.

## Why it matters for the app

Login, session restore and the quick unlock on the Lock screen. The app keeps the refresh token on the phone and unlocks it with the PIN and biometrics without calling the server. That is only safe if the server agrees. We need token lifetimes to decide when to ask for the password again.

## Proof

Calls #0006, #0156 to #0158, #0198 to #0202, #0208 to #0211. Full requests and responses: docs/api/log/

## What we need from backend

1. How long do the access token and the refresh token live?
2. Can a trusted phone skip the emailed code? If yes, which call or field marks the phone as trusted?
3. The server has no login by PIN. Confirm that the app should keep the refresh token on the phone and unlock it locally, and that the refresh token being protected only by the PIN and biometrics is acceptable.
4. If the unlock choice (PIN or password) should follow the user across devices, which profile field holds it?

