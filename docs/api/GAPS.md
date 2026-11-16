# Gaps

Where the backend and the app's screens do not line up. Nothing here is fixed by building new screens; each item is a decision for the product owner, the designer or the backend developer.

Status: **open** (needs a decision), **question** (needs an answer from the backend developer), **closed**.

## Backend asks for something no screen collects

| # | Gap | Proof | Status |
|---|---|---|---|
| B1 | Register requires `businessName`. Create account has no business name field. | #0005 | open |
| B2 | Register takes everything in one call (email, names, phone, password). The app verifies the email first, then collects details and password. The order may need to change, or the email step may need a different call. | #0005, #0008 | question |

## Screens with no endpoint found yet

Found by reading the endpoint list only. Each needs a real call before it counts.

| # | Screen | Status |
|---|---|---|
| S1 | Trusted devices (list, revoke) | question |
| S2 | Notifications list and unread count | question |
| S3 | Statement export | question |
| S4 | Delete account | question |
| S5 | USDT and USDC wallets | question |
| S6 | Nationality step in create account | question |

## Backend features with no screen

| # | Feature | Status |
|---|---|---|
| F1 | China payments (quote, review, invoice upload, receipt): the app has a send flow, but not these steps | open |
| F2 | KYC tiers 2 and 3 (business documents, directors, invitations) | open |
| F3 | Login code step (`/auth/verify-otp`) and two factor setting | open |

## Docs problems

| # | Problem | Proof |
|---|---|---|
| D1 | Swagger shows every response as `data: {}` and request bodies as loose examples | api-docs.json |
| D2 | Swagger marks public calls like register as needing a token; they do not | #0005 |
| D3 | No plain login endpoint is named; `/auth/verify` is the login | #0006 |
| D4 | Unknown routes return HTML instead of the JSON error shape | #0004 |
