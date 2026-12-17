---
kind: Question
priority: blocking
side: both
area: kyc
sources: old drafts 15; asks A3, A5; gaps T1, T2, T3
---

# [Backend] Staging: how to complete Dojah, approve tier 1 and fund test users

## Kind

Question

## Summary

Without identity tier 1 a test user has no accounts and cannot move money, so we cannot see convert, send or China payments. Identity checks on staging run in Dojah test mode, and the Dojah widget needs a camera. We need a way to get a test user to tier 1 with a balance.

## Where

- Endpoint: `POST /api/v1/kyc/tier-1/sessions`, `GET /api/v1/kyc/tier-1`, `POST /api/v1/account/provision`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test users: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`) and `zolantest1116b@fldubai.com` (id `cmwiz6no2000o0xpkk5jygyxa`)

## What we sent

Start tier 1 for the second test user (#0254):

```http
POST /api/v1/kyc/tier-1/sessions
Authorization: Bearer [redacted]
```

```json
{ "nin": "[private]", "consentGranted": true }
```

## What came back

`201` (#0254, trimmed):

```json
{ "success": true, "message": "Tier 1 verification session created.", "data": { "referenceId": "ZOLAN-T1-[id]", "provider": "DOJAH", "status": "CREATED", "widget": { "provider": "DOJAH", "type": "custom", "appId": "[id]", "publicKey": "test_pk_[...]", "widgetId": "[id]" } } }
```

The key prefix `test_pk_` tells us the widget is in Dojah test mode. After this, `GET /kyc/tier-1` shows `status: "CREATED"`, `canStart: false`, `canRetry: true` and tier still `NONE` (#0255). The widget has not been completed, so we do not know what happens next.

For the first test user, which has no tier: `POST /account/provision` answers `403 "KYC verification required to provision accounts"` (#0167), and `GET /kyc/limits` shows `transactionsEnabled: false` (#0023).

## What we expected

A documented way for a test user to reach tier 1, and a way to put test money in an account, without real identity documents or real money.

## Why it matters for the app

Every money screen: wallets, convert, send, China payments, add money. Blocks the flow for testing. We cannot see any success response for these screens.

## Proof

Calls #0023, #0024, #0027, #0167, #0168, #0253 to #0255. Full requests and responses: docs/api/log/

## What we need from backend

1. How should a test user complete the Dojah widget on staging? Is there a test NIN or a way to skip the camera step?
2. Can backend approve tier 1 for our two test users from the admin side? User ids are above.
3. After tier 1, how do we fund a test account (NGN or CNY), without real money?
4. Are the payment providers (Paystack, Kora, China payout) also in test mode on staging?
5. Do text message codes send on staging, or is there a fixed test code? Our test numbers cannot receive texts.
