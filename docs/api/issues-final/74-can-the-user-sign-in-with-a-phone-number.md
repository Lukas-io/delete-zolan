---
kind: Question
priority: high
side: both
area: auth
sources: asks A11; gaps S107
---

# [Backend] Can the user sign in with a phone number?

## Kind

Question

## Summary

The login screen accepts a phone number as well as an email, but the server login takes an email only. Either the server takes a phone number here, or we remove the option from the screen.

## Where

- Endpoint: `POST /api/v1/auth/verify`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

Nothing new. The login call is `POST /auth/verify` with `{ "email", "password" }` (#0006, #0156). We did not send a phone number.

## What came back

Not applicable.

## What we expected

A decision from the backend developer. If a phone number is supported, the same steps and errors as email sign in (password, then the code step).

## Why it matters for the app

Login. Workaround exists: remove the phone number option from the field.

## Proof

Calls #0006, #0156. Gap row S107.

## What we need from backend

1. A decision: will login by phone number be supported? If yes, when, and with which field?
2. If no, confirm and we remove the option from the screen.
