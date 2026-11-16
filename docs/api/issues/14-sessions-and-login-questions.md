# [Backend] Sessions and login: token lifetimes, emailed code, PIN unlock

- Kind: Question
- Labels: backend, question
- Gap ids: Q7, Q8, F3, F6, E12
- Status: draft (not filed)

## Kind

Question

## Summary

We need to design login and session restore, and need answers about how long tokens live, whether every login needs an emailed code, how a trusted phone fits in, and whether a PIN can unlock a session. We also found that a password change does not end other sessions.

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

Login, quick PIN unlock, Settings, Security. The app today goes from password straight in, with no code screen, and has a quick PIN login. Blocks the flow until answered.

## Proof

Calls #0006, #0156 to #0158, #0198 to #0202, #0208 to #0211. Full requests and responses: docs/api/log/

## What we need from backend

1. How long do the access token and the refresh token live?
2. Does every login ask for an emailed code? What is the rule that decides, apart from the user setting?
3. Can a trusted phone skip the code? If yes, which call or field marks the phone as trusted?
4. Is there, or will there be, a call to unlock a session with a PIN? If not, confirm that the app should keep the refresh token on the phone and unlock locally.
5. Should a password change end other sessions? Today it does not. Should a password reset also end access tokens that are still valid?
