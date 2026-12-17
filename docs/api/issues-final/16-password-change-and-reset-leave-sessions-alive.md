---
kind: Bug
priority: high
side: both
area: auth
sources: old drafts 41; asks A14; gaps E12, S97
---

# [Backend] Password change keeps every session alive, reset leaves the access token valid

## Kind

Bug

## Summary

After `PATCH /auth/password`, the old access token and the old refresh token both still work. After a password reset, the refresh token is revoked but the old access token still works until it expires. Someone who stole a session keeps it after the owner changes the password.

## Where

- Endpoint: `PATCH /api/v1/auth/password`, `POST /api/v1/auth/password-reset/complete`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Change the password (#0196, #0197 for the wrong password case), then check the old tokens:

```http
GET /api/v1/user/me
Authorization: Bearer [old access token]
```

```http
POST /api/v1/auth/refresh
```

```json
{ "refreshToken": "[old refresh token]" }
```

Then reset the password with the email code (`POST /auth/password-reset/complete`, #0208) and check the old tokens again.

## What came back

After the password change (#0198, #0199): `GET /user/me` returns `200`, and refresh returns `200`:

```json
{ "success": true, "message": "Token refreshed.", "data": { "accessToken": "[redacted]", "refreshToken": "[redacted]" } }
```

After the reset (#0208 returns `200 "Password reset successfully. Please sign in."`): `GET /user/me` with the old access token still returns `200` (#0209). Refresh with the old refresh token returns `401 "Token reuse detected. All sessions have been revoked."` (#0210, see issue 15).

## What we expected

A password change or reset ends all other sessions, or at least the refresh tokens (after a change, keep the session that made it). The access token should stop working too, or its life should be short and documented.

## Why it matters for the app

Change Password, Forgot Password, Security. Workaround exists: the app signs itself out locally after a change, but it cannot end a session on another device. Blocks a safe reset story.

## Proof

Calls #0196 to #0199, #0208 to #0210.

Full requests and responses: docs/api/log/

## What we need from backend

1. A fix: revoke other sessions on password change and revoke the access token on reset.
2. An answer: how long does an access token live, and is there a revocation list (logout does revoke it, see issue 13)?
