---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 09; asks A15; gaps D4
---

# [Backend] Errors are not always JSON: HTML 404s, no errors array on some

## Kind

Bug

## Summary

Most errors are `{ success: false, message, errors: [{ field, message }] }`. An unknown route returns an HTML page, some validation errors have a `message` only, and union errors say only "Invalid input" with an empty `field`.

## Where

- Endpoint: several, listed below
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
GET /api/v1/does-not-exist
```

(no token, #0004)

## What came back

#0004, status `404`, `Content-Type: text/html; charset=utf-8`, body (trimmed):

```html
<!DOCTYPE html> ... <pre>Cannot GET /api/v1/does-not-exist</pre> ...
```

Other shapes that differ from the usual one:

| Call | Request | Status | Body |
|---|---|---|---|
| #0077 | `GET /transfer/institutions` (no query) | 400 | `{ "success": false, "message": "country_iso_code is required" }` |
| #0100 | `GET /user/search` (no query) | 400 | `{ "success": false, "message": "q is required" }` |
| #0107 | `POST /transfer/quote` | 400 | `errors: [{ "field": "", "message": "Invalid input" }]` |
| #0105 | `POST /transfer/recipients` `{}` | 400 | `errors: [{ "field": "payeeType", "message": "Invalid input" }]` |
| #0090 | `GET /kora/banks` | 500 | `{ "success": false, "message": "Internal server error" }` |

The usual shape, for contrast (#0005, `POST /auth/register` with `{}`):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "email", "message": "Invalid input: expected string, received undefined" } ] }
```

## What we expected

Every response from `/api/v1`, including 404 and 500, is JSON in one shape. Every validation error has an `errors` array. A union error names the allowed options.

## Why it matters for the app

All screens. The app parses errors as JSON; an HTML body breaks that parse. Workaround exists: the app can fall back to a generic message when parsing fails, but it loses the real reason.

## Proof

Calls #0004, #0005, #0077, #0090, #0100, #0105, #0107. Full requests and responses: docs/api/log/

## What we need from backend

1. A JSON `404` (and `405`) for unknown routes under `/api/v1`.
2. An `errors` array on every validation error, including `/transfer/institutions` and `/user/search`.
3. Union errors that list the accepted values (see also the question about `/transfer/quote` and `/transfer/recipients`).
