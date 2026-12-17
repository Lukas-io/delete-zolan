---
kind: Bug
priority: high
side: both
area: auth
sources: old drafts 40; asks A14; gaps E11, S97
---

# [Backend] Every dead refresh token answers "Token reuse detected"

## Kind

Bug

## Summary

`POST /auth/refresh` answers `401 "Token reuse detected. All sessions have been revoked."` for any refresh token that is no longer valid, including one from a normal logout, a logout of all devices and a password reset. A real reuse alarm and an ordinary signed-out token look the same, so the app cannot show the right message.

## Where

- Endpoint: `POST /api/v1/auth/refresh`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Refresh with a token whose session was ended on purpose. Three cases:

```http
POST /api/v1/auth/refresh
```

```json
{ "refreshToken": "[redacted]" }
```

1. After `POST /auth/logout` with the refresh token in the body (#0240).
2. After `POST /auth/logout-all` (#0245).
3. After a password reset (#0210).

## What came back

All three return `401` with the same body (#0240, #0245, #0210):

```json
{ "success": false, "message": "Token reuse detected. All sessions have been revoked." }
```

A live refresh token returns `200 "Token refreshed."` (#0158, #0163).

## What we expected

A normal logout or a revoked session should say something like 'Session ended' with a `code`. 'Token reuse detected' should only appear when a token that was already rotated is sent again. The app also needs to tell the two apart: an ended session means show Login, a reuse alarm may need a security notice.

## Why it matters for the app

Session restore, Welcome back passcode, Logout, Security. Workaround exists: the app treats every `401` on refresh as signed out and cannot warn about a real theft alarm. Minor.

## Proof

Calls #0240, #0245, #0210. Compare #0158, #0163.

Full requests and responses: docs/api/log/

## What we need from backend

1. A fix: a distinct message and `code` for an ended session and for real reuse (see issue 32).
2. An answer: does a logout trigger the reuse path on purpose?
