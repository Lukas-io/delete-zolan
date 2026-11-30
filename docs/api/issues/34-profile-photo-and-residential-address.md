# [Backend] Profile photo and residential address: where do they live?

- Kind: Question
- Labels: backend, question
- Gap ids: S14
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a profile photo and a residential address on the Account screens. `/user/me` has neither, and `PATCH /user/profile` only edits names, username and phone. Where should the app read and write them?

## Where

- Endpoint: `GET /api/v1/user/me`, `PATCH /api/v1/user/profile`, `POST /api/v1/uploads/signature`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

`PATCH /user/profile` with fields the user can see in the design (#0184 to #0188). The call that matters here (trimmed):

```http
PATCH /api/v1/user/profile
```

```json
{ "country": "[value]" }
```

## What came back

Fields the server does not take are ignored with "No fields provided" (see draft 10). `/user/me` (#0183) has no photo field and no address field. `POST /uploads/signature` gives a signed upload for a file (#0145, folder `zolan/kyc`), but nothing says how to attach the file to the profile. The only address fields we found are on China payout sender (#0219) and on the tier 2 draft (#0176).

## What we expected

A field and a call for each, using the design's labels:

| Design item | Where | Today |
|---|---|---|
| "Choose Photo" (profile picture) | Account (Personal) and Account (Business) | none |
| "RESIDENTIAL ADDRESS" with "Address" | Account (Personal) and Account (Business) | none |
| Business logo "Choose Photo" | Account (Business) | `POST /merchant/details/logo-upload-signature`, on the merchant side only. Never called. |

## Why it matters for the app

Account, view and edit profile. Workaround exists: hide the photo and the address. Then those parts of the design are missing.

## Proof

Calls #0145, #0176, #0183, #0184 to #0188, #0219. Full requests and responses: docs/api/log/

## What we need from backend

1. Photo: which call stores it? Is it `POST /uploads/signature`, then a field (for example `avatarUrl`) on `PATCH /user/profile`? Which folder, and what size and type limits?
2. Does `/user/me` return the photo URL, and in which field?
3. Address: which fields (street, city, state, postal code, country), and which call sets them? Is it the same address as the tier 2 KYC address (`/kyc/tier-2/*`), or a separate one?
4. Business logo: is it `/merchant/details/logo-upload-signature` (which needs a merchant, see draft 27), or the same as the profile photo?
5. For "No fields provided": which fields of `PATCH /user/profile` can change (see draft 10)?
