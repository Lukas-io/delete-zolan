---
kind: Bug
priority: high
side: both
area: auth
sources: old drafts 04; asks A14; gaps E7, S97
---

# [Backend] POST /auth/logout with an empty body leaves the refresh token working

## Kind

Bug

## Summary

`POST /auth/logout` with `{}` answers "Signed out." and kills the access token, but the refresh token from the same session still works and returns a new access token. Only a logout that includes `refreshToken` in the body ends the session.

## Where

- Endpoint: `POST /api/v1/auth/logout`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

Step 1, logout with an empty body (#0234):

```http
POST /api/v1/auth/logout
Authorization: Bearer [redacted]
```

```json
{}
```

Step 2, refresh with the refresh token of that session (#0236):

```http
POST /api/v1/auth/refresh
```

```json
{ "refreshToken": "[redacted]" }
```

## What came back

Step 1, `200` (#0234):

```json
{ "success": true, "message": "Signed out.", "data": null }
```

The old access token is then refused (#0235: `401 "Token has been revoked"`). Step 2, `200` (#0236):

```json
{ "success": true, "message": "Token refreshed.", "data": { "accessToken": "[redacted]", "refreshToken": "[redacted]" } }
```

The new access token works again (#0237, `GET /user/me` returns 200).

For comparison, logout with `{ "refreshToken": "[redacted]" }` (#0238) and `POST /auth/logout-all` (#0243) both end the session: refresh afterwards returns 401 (#0240, #0245).

## What we expected

A logout ends the whole session, with or without a body. If the refresh token must be sent, an empty body should be a `400`, not a success.

## Why it matters for the app

Log out, and any "sign out" in Settings. A user who taps Log out on a lost or shared phone would believe the session is over while it can be revived. Workaround exists: the app always sends the refresh token.

## Proof

Calls #0234 to #0240, #0243 to #0245.

Full requests and responses: docs/api/log/

## What we need from backend

1. Make `POST /auth/logout` revoke the refresh token of the session without needing it in the body, or reject an empty body with a `400`.
2. Confirm that sending `refreshToken` is the intended way to log out.
