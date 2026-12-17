---
kind: Bug
priority: normal
side: personal
area: account
sources: old drafts 10; asks A33; gaps E13
---

# [Backend] PATCH /user/profile ignores dateOfBirth, businessName, country, email

## Kind

Bug

## Summary

`PATCH /user/profile` accepts `firstName`, `middleName`, `lastName` and `username` (proven), and validates `phoneNumber`. It drops `dateOfBirth`, `businessName`, `country` and `email` without saying so. When one of those is the only field sent, the answer is `400 "No fields provided"`, even for a valid value.

## Where

- Endpoint: `PATCH /api/v1/user/profile`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
PATCH /api/v1/user/profile
Authorization: Bearer [redacted]
```

```json
{ "dateOfBirth": "1990-04-12" }
```

Other calls:

| Call | Body | Status |
|---|---|---|
| #0184 | `{ "dateOfBirth": "not-a-date" }` | 400 |
| #0186 | `{ "businessName": "Ada Imports" }` | 400 |
| #0187 | `{ "country": "zzz" }` | 400 |
| #0188 | `{ "email": "other@example.com" }` | 400 |
| #0182 | `{ "middleName": "Ngozi" }` | 200, `Profile updated.` |

## What came back

#0185, `400`, same body for all four ignored fields:

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "", "message": "No fields provided" } ] }
```

#0151 sent invalid values for eight fields at once. Only `username`, `firstName`, `lastName` and `phoneNumber` were reported. `dateOfBirth: "zzz"`, `businessName: ""` and `country: "zzz"` produced no error.

## What we expected

Either the four fields are editable, or the server says they are not (a clear error naming the field). A value like `dateOfBirth: "not-a-date"` should not look the same as a valid one.

## Why it matters for the app

Edit profile screen. The app cannot tell which fields it may show as editable. Workaround exists: show only the fields we proved work.

## Proof

Calls #0150, #0151, #0182, #0184 to #0188. Full requests and responses: docs/api/log/

## What we need from backend

1. The list of editable profile fields and the format of each.
2. A clear error for fields that cannot be changed, instead of "No fields provided".
3. If `dateOfBirth`, `country` or `businessName` are meant to be editable, how (another endpoint?).
