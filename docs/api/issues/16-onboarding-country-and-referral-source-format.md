# [Backend] Onboarding: format of country, and a fixed list for referralSource?

- Kind: Question
- Labels: backend, question
- Gap ids: B4, Q6
- Status: draft (not filed)

## Kind

Question

## Summary

`POST /auth/complete-onboarding` requires `country` and `referralSource` as non-empty text. It accepts any text for both, so we do not know the intended format. `primaryInterests` has a fixed list, so we assume the other two might too.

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
{ "country": "NG", "referralSource": "friend", "primaryInterests": ["pay_suppliers_fast", "buy_rmb_with_ngn"] }
```

Other calls:

| Call | Body | Status |
|---|---|---|
| #0035 | `{ "country": "", "referralSource": "" }` | 400, each needs 1+ characters, `primaryInterests` needs one |
| #0037 | `country: "Nigeria"`, `referralSource: "x"`, `primaryInterests: ["x"]` | 400, only `primaryInterests.0` reported |

## What came back

#0038, `200`:

```json
{ "success": true, "message": "Onboarding complete.", "data": null }
```

`GET /user/me` then shows `"country": "NG"` and `hasOnboarded: true` (#0041). In #0037 the server reported no error for `country: "Nigeria"` or `referralSource: "x"`; it rejected only `primaryInterests`, with the seven allowed values.

## What we expected

A stated format for `country` (ISO code like `NG`, or the full name) and either a fixed list or a free text rule for `referralSource`.

## Why it matters for the app

Onboarding. The app has a nationality step that gives a country, but no referral screen. Workaround exists: send an ISO code (`NG`), which the server accepted, and a fixed text value.

## Proof

Calls #0035, #0037, #0038, #0041. Full requests and responses: docs/api/log/

## What we need from backend

1. Which format should `country` be? Our country list comes from `GET /locations/countries`, which returns `iso_code` and `name`.
2. Is there a fixed list of `referralSource` values? If it is free text, what is the maximum length?
3. Is `country` the country of residence, of the business, or of nationality?
