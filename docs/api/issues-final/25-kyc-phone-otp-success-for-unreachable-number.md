---
kind: Bug
priority: normal
side: personal
area: kyc
sources: old drafts 11; asks A56; gaps E14
---

# [Backend] POST /kyc/phone/otp succeeds for a number that cannot get texts

## Kind

Bug

## Summary

`POST /kyc/phone/otp` returned `{ success: true }` for a Nigerian toll-free number that cannot receive texts. The response does not say whether a text was really sent, so the app cannot tell a delivery failure from a success.

## Where

- Endpoint: `POST /api/v1/kyc/phone/otp`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/kyc/phone/otp
Authorization: Bearer [redacted]
```

```json
{ "phone": "[private]" }
```

The number is a toll-free Nigerian number used by the test account. It is the same number the account was registered with. We sent the request once.

## What came back

`200` (#0171):

```json
{ "success": true, "message": "Success", "data": { "success": true } }
```

For comparison, an empty body (#0170) gives a validation error for `phone`.

## What we expected

Either an error when the number is invalid or the text could not be sent, or a response field that says the text was sent (and to which channel). We do not know whether staging sends real texts at all.

## Why it matters for the app

Identity verification, phone code step. If sending fails, the user waits for a code that never comes, and the app shows no reason. Workaround exists: a resend button and a timer, without any error detail.

## Proof

Calls #0170, #0171. Full requests and responses: docs/api/log/

## What we need from backend

1. Do texts really send on staging? Is there a fixed test code?
2. A failure response when the text cannot be sent, or a field that tells the app what happened.
3. Confirm that `POST /kyc/phone/verify` is the call that checks the code, and its fields. We did not call it.
