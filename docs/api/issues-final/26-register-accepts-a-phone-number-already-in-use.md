---
kind: Bug
priority: normal
side: both
area: auth
sources: old drafts 23; asks A56; gaps E15
---

# [Backend] POST /auth/register accepts a phone number that another account already uses

## Kind

Bug

## Summary

`POST /auth/register` returned `201` for a new email that used the phone number of an existing, verified account. A repeated email is refused with `409` and `code: "EMAIL_ALREADY_EXISTS"`, but nothing stops a repeated phone number.

## Where

- Endpoint: `POST /api/v1/auth/register`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`). It was registered in #0017 and verified in #0018.

## What we sent

A new email, with the phone number of the account above (#0264):

```http
POST /api/v1/auth/register
```

```json
{ "email": "zolandupphone1116@fldubai.com", "firstName": "Adaeze", "lastName": "Okonkwo", "businessName": "Ada Imports", "phoneNumber": "[same phone number as #0017]", "password": "[redacted]" }
```

## What came back

#0264, `201`:

```json
{ "success": true, "message": "Account created.", "data": { "challengeId": "e583b507-59f9-4811-8bc7-bf1ccdc34fcc", "resendAvailableIn": 60 } }
```

For contrast, a repeated email (#0262), `409`:

```json
{ "success": false, "message": "An account with this email already exists.", "code": "EMAIL_ALREADY_EXISTS" }
```

## What we expected

Either phone numbers are unique, and register answers `409` with a code such as `PHONE_ALREADY_EXISTS`. Or backend confirms that sharing a number is allowed.

## Why it matters for the app

Create account screen. The phone number is later used for the KYC phone code, so two accounts on one number could mix up who gets the code. The app also needs to know whether it should show a "number already in use" error.

## Proof

Calls #0017, #0018, #0262 and #0264.

Full requests and responses: docs/api/log/

Note for the developer: the test user this call created is `zolandupphone1116@fldubai.com`. It was never confirmed and is safe to delete.

## What we need from backend

1. Is the phone number meant to be unique?
2. If yes, reject a repeated number at register with a code, as is done for email.
