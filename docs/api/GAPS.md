# Gaps

Where the backend and the app's screens do not line up. Nothing here is fixed by building new screens; each item is a decision for the product owner, the designer or the backend developer.

Status: **open** (needs a decision), **question** (needs an answer from the backend developer), **closed**.

## Backend asks for something no screen collects

| # | Gap | Proof | Status |
|---|---|---|---|
| B1 | Register requires a non-empty `businessName`. Create account has no business name field. | #0013, #0014 | open |
| B2 | Register takes everything in one call (email, names, phone, password) and only then emails a code. The app asks for the email, checks the code, then collects details and password. The step order in the app has to change, or the server needs an email-only first step. | #0017, #0018 | open |
| B3 | Onboarding requires `referralSource` (free text) and at least one `primaryInterests` value from a fixed list of seven. The app has no screen for either. | #0035, #0037 | open |
| B4 | Onboarding requires `country`. The app has a nationality step, but the server accepts any text here (both `"Nigeria"` and `"NG"` passed validation, and it stores the value as sent), so the expected format is unknown. | #0037, #0038, #0041 | question |

## Screens with no endpoint found yet

Found by reading the endpoint list only. Each needs a real call before it counts.

| # | Screen | Status |
|---|---|---|
| S1 | Trusted devices (list, revoke) | question |
| S2 | Notifications list and unread count | question |
| S3 | Statement export | question |
| S4 | Delete account | question |
| S5 | USDT and USDC wallets. The server only names NGN, USD and CNY. | question (#0028, #0032) |
| S6 | Wallets for a brand new user. The app shows wallets straight away; the server gives a new user none. | open (#0021, #0022) |
| S7 | `GET /user/search` always returns an empty list: by exact username, by email, by the `@zolan.com` alias, and by first name. Which field it matches, and which users it can find, is unknown. Needed to send to another Zolan user. | question (#0275 to #0278) |

## Backend features with no screen

| # | Feature | Status |
|---|---|---|
| F1 | China payments (quote, review, invoice upload, receipt): the app has a send flow, but not these steps | open |
| F2 | KYC tiers 2 and 3 (business documents, directors, invitations) | open |
| F3 | Email code on login. Login always answers `requiresTwoFactor: true` and emails a sign-in code; only the code step signs the user in. The app goes from password straight in, with no code screen. | open (#0156, #0157) |
| F4 | CNY as a third wallet currency | open (#0027) |
| F5 | A server made username and `@zolan.com` email alias on every profile | open (#0019) |
| F7 | Identity verification runs through Dojah. Starting tier 1 needs the user's NIN and a consent tick, and returns a Dojah `appId`, `widgetId`, `publicKey` and a `referenceId`. The phone must open Dojah's widget with those, then call a "completed" endpoint. The app has a verification entry point but no NIN field, no consent step and no Dojah widget. | open (#0173, #0254, #0255) |
| F8 | KYC also has a phone code step (`POST /kyc/phone/otp`, `/kyc/phone/verify`) and a long business form (`POST /kyc/submit`: registered name, trading name, RC number, TIN and more). No screens for either. | open (#0170, #0171, #0175) |
| F9 | Requesting a naira account needs `consent: true` and tier 1. The app asks for a BVN on that screen; the server does not take one there. | open (#0166, #0168) |
| F6 | The server has no login by PIN. The app's quick PIN login would have to unlock a session stored on the phone (using the refresh token), not log in with the PIN. | open (#0006, #0158) |

## Screens that promise more than the backend does

| # | Gap | Proof | Status |
|---|---|---|---|
| M1 | Convert: the app converts between any wallets. The server only converts NGN to CNY and CNY to NGN; every USD pair is refused. | #0064 to #0069 | open |
| M2 | Convert asks for the transaction PIN in the app. The server's convert call takes no PIN. | #0117 to #0119 | question |
| M3 | Send: the server's transfer quote and recipient bodies could not be worked out from its errors (it only says "Invalid input"). The send flow cannot be mapped without the backend's field list. | #0105 to #0115 | question |
| M4 | The transaction list filter fails on the server for some types: `type=TRANSFER` and `type=DEPOSIT` return a 500 error. | #0059, #0061 | question |

## Server errors found while exploring

| # | Problem | Proof |
|---|---|---|
| E1 | `GET /transfer/fx-quote` always returns a 500 error | #0076, #0081 to #0085 |
| E2 | `GET /kora/banks` returns a 500 error | #0090 |
| E3 | `GET /account/transactions` returns a 500 error for an unknown `type` or `status`, instead of a validation error | #0054, #0055 |
| E4 | `PUT /user/china-payout-sender` accepts an empty body and saves a row of empty values | #0144 |
| E5 | Estimate and quote disagree on the NGN to CNY rate (0.00449741 against 0.00465441) | #0072, #0073 |
| E6 | `POST /transfer` only checks the PIN for 4 or more characters, while the PIN itself must be exactly 6 digits | #0120, #0141 |
| E7 | `POST /auth/logout` with an empty body signs out the access token but leaves the refresh token working, so the session can be brought back. Sending the refresh token in the body ends both. | #0234 to #0240 |
| E8 | `PUT /user/china-payout-sender` accepts any text in almost every field (a date as `12/04/1990`, a country as `NGA`, an empty postcode). Only `idType` is checked. | #0220 |
| E9 | A wrong current PIN returns `409`, where every other wrong-credential answer is `401` or `400` | #0192 |
| E10 | Only two errors carry a machine-readable `code` (`KYC_TIER_REQUIRED` and `EMAIL_ALREADY_EXISTS`). Every other error has only a sentence, so the app would have to match on wording. | #0168, #0262 |
| E11 | Any dead refresh token answers "Token reuse detected. All sessions have been revoked.", even after a normal logout. The app cannot tell a real reuse alarm from an ordinary signed-out token. | #0240, #0245 |
| E12 | A password change keeps every existing session alive (old access and refresh tokens still work). A password reset revokes the refresh token but the access token keeps working until it expires. | #0198, #0199, #0210 |
| E13 | `PATCH /user/profile` silently ignores `dateOfBirth`, `businessName`, `country` and `email` and answers "No fields provided", so the app cannot tell which fields are editable | #0184 to #0188 |
| E14 | `POST /kyc/phone/otp` answered success for a toll-free number that cannot receive texts | #0171 |
| E15 | Register accepts a phone number that a verified account already uses (a new email with that phone returns 201). A repeated email is refused. So phone is not unique while email is. | #0264, #0262 |
| E16 | Login tells a caller whether an email has an account: an unknown email is `404 "No account found with this email."`, a known email with a wrong password is `401 "Password is incorrect."`. Password reset is careful and gives one neutral answer. Register also reveals it (`409 EMAIL_ALREADY_EXISTS`). | #0260, #0155, #0261 |
| E17 | A body that is not valid JSON (cut off half way) returns `500 Internal server error`, not a `400`. A JSON list where an object is expected does return a proper `400`. | #0287, #0288 |
| E18 | The `Idempotency-Key` header is ignored on create: the same `POST /china-payments/beneficiaries` body sent twice with the same key made two rows. A retry on a weak connection could act twice. | #0297, #0298 |
| E19 | Tier 1 `.../completed` trusts the caller that the Dojah widget finished: with the owner's go-ahead, calling it on a session that never ran the widget returned `200`, recorded `providerStatus: "WidgetCompleted"` and moved the session to `PROCESSING`. The tier was **not** granted (stayed `NONE`), so the call alone does not pass KYC, and `canRetry` stayed true. Open: whether a backend job then polls Dojah and, in test mode, flips `PROCESSING` to verified. | #0305, #0306, #0309 |

## Test setup problems

| # | Problem | Status |
|---|---|---|
| T1 | The persona's phone cannot receive texts. Any step that texts a code needs a real number. | open |
| T2 | Identity checks on staging run in Dojah's test mode (the widget key starts with `test_pk_`), not against the real registry. Whether money providers are also in test mode, and how to fund a test account, is still unknown. | question (#0254) |
| T3 | The Dojah widget needs a camera, so the face step cannot be done from the terminal. A person has to complete it, or the backend approves the test user from the admin side. | open (#0254) |

## Docs problems

| # | Problem | Proof |
|---|---|---|
| D1 | Swagger shows every response as `data: {}` and request bodies as loose examples | api-docs.json |
| D2 | Swagger marks public calls like register as needing a token; they do not | #0005 |
| D3 | No plain login endpoint is named; `/auth/verify` is the login | #0006 |
| D4 | Unknown routes return HTML instead of the JSON error shape | #0004 |
| D5 | Swagger says errors carry `code` and `details`; real validation errors carry `errors: [{ field, message }]` and no code | #0005 |
