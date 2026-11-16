# [Backend] Onboarding needs referralSource and primaryInterests, app has none

- Kind: Gap
- Labels: backend, enhancement
- Gap ids: B3
- Status: draft (not filed)

## Kind

Gap

## Summary

`POST /auth/complete-onboarding` requires `referralSource` (free text) and at least one `primaryInterests` value from a fixed list of seven. The app has no screen that collects either. Product needs backend input before it decides what to do.

## Where

- Endpoint: `POST /api/v1/auth/complete-onboarding`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
POST /api/v1/auth/complete-onboarding
Authorization: Bearer [redacted]
```

```json
{ "country": "", "referralSource": "" }
```

(#0035, sent empty to read the required fields.)

## What came back

`400` (#0035):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "country", "message": "Too small: expected string to have >=1 characters" }, { "field": "referralSource", "message": "Too small: expected string to have >=1 characters" }, { "field": "primaryInterests", "message": "Select at least one primary interest." } ] }
```

The allowed `primaryInterests` values (#0037): `buy_rmb_with_ngn`, `best_rmb_rates`, `pay_alipay`, `pay_wechat`, `pay_china_bank`, `pay_suppliers_from_wallet`, `pay_suppliers_fast`.

A valid call returned `200 "Onboarding complete."` and set `hasOnboarded: true` (#0038, #0041).

## What we expected

Not decided. We need to know what these fields are used for.

## Why it matters for the app

Sign up, right after the email is confirmed. What the app does today: it has a nationality step, and no screen for how the user heard about Zolan or what they want to do. Blocks the flow: the call cannot succeed without both fields, and `hasOnboarded` stays `false` until it does.

## Proof

Calls #0035, #0037, #0038, #0041. Full requests and responses: docs/api/log/

## What we need from backend

1. Is the app allowed to skip `referralSource` and `primaryInterests`, or must the user choose?
2. What are they used for (marketing, product, compliance)? Does `hasOnboarded` gate anything else?
3. Can the call take defaults, for example an empty list, if the user did not choose?
4. Can the list of seven interests be read from an endpoint, so the app does not hard code it?
