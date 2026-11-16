# [Backend] Register needs businessName and every field before the email code

- Kind: Gap
- Labels: backend, enhancement
- Gap ids: B1, B2, Q4, Q5
- Status: draft (not filed)

## Kind

Gap

## Summary

The API's register call requires a non-empty `businessName` and takes email, names, phone and password in a single call, then emails the code. The app verifies the email first, collects the rest later, and has no business name field. Product needs backend input before it decides what to change.

## Where

- Endpoint: `POST /api/v1/auth/register`, `POST /api/v1/auth/verify-email`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/auth/register
```

```json
{ "email": "adaimports1116@fldubai.com", "firstName": "Adaeze", "lastName": "Okonkwo", "businessName": "Ada Imports", "phoneNumber": "[private]", "password": "[redacted]" }
```

Then `POST /auth/verify-email` with `{ "challengeId": "[uuid]", "email": "...", "code": "[6 digits]" }` (#0018).

## What came back

Register, `201` (#0017). A 6 digit code is emailed, valid 10 minutes:

```json
{ "success": true, "message": "Account created.", "data": { "challengeId": "[uuid]", "resendAvailableIn": 60 } }
```

Verify email, `200` (#0018): `user { id, email, businessName }`, `accessToken`, `refreshToken`. The user is signed in from here.

With an empty `businessName` (#0014, other fields valid, email deliberately invalid so nothing is created):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "email", "message": "Invalid email address" }, { "field": "businessName", "message": "Business name is required." } ] }
```

## What we expected

Not decided. We need to know what the backend intends before we say what we expected.

## Why it matters for the app

Create account flow. What the app does today: it asks for the email, checks the emailed code, then collects names, phone and password. It has no business name field. Blocks the flow: the app's step order cannot call the API as it is.

## Proof

Calls #0005, #0013, #0014, #0017, #0018. Full requests and responses: docs/api/log/

## What we need from backend

1. Is Zolan business only, or should a personal account be possible without `businessName`?
2. If `businessName` stays required, is it only needed at register, or can it be set later (profile edit ignores it, see the profile issue)?
3. Is there a way to verify the email before collecting the other fields? For example an email-only first step.
4. If not, confirm that the order is register (all fields), then verify-email, and that no tokens come before the code.
