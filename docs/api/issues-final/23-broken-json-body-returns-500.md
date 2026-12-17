---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 22; asks A15; gaps E17
---

# [Backend] A cut-off JSON body returns 500 instead of 400

## Kind

Bug

## Summary

`POST /auth/verify` answers `500 Internal server error` when the JSON body stops half way. A JSON list sent instead of an object gets a proper `400` validation error, so the server already handles one kind of bad body well.

## Where

- Endpoint: `POST /api/v1/auth/verify`. We did not try other routes.
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

The body stops after the `password` key (#0287):

```http
POST /api/v1/auth/verify
Content-Type: application/json

{"email": "adaimports1116@fldubai.com", "password":
```

For contrast, a JSON list `[]` to the same route (#0288).

## What came back

The cut-off body (#0287), `500`:

```json
{ "success": false, "message": "Internal server error" }
```

The JSON list (#0288), `400`:

```json
{ "success": false, "message": "Validation failed", "errors": [{ "field": "", "message": "Invalid input: expected object, received array" }] }
```

## What we expected

`400` with a clear message, for example "Request body is not valid JSON". This should be the same on every route.

## Why it matters for the app

Minor. A `500` makes the app show "something went wrong", and it hides real client bugs. With a `400` the app and the team can tell a bad request from a server fault.

## Proof

Calls #0287 and #0288.

Full requests and responses: docs/api/log/

## What we need from backend

1. Return `400` with a clear message for any body that is not valid JSON, on every route.
