# Flow map

Each app screen, the endpoints it calls, and the order. A row is only filled in once a logged call proves it. Call numbers refer to [log/](log/). Field level detail for every endpoint is in [ENDPOINTS.md](ENDPOINTS.md).

## Basics (proven)

| Fact | Proof |
|---|---|
| Routes live under `/api/v1`; `/health` does not | #0001, #0002 |
| Success is `{ success: true, message, data }`. `data` can be `null`. | #0002, #0038 |
| A missing or bad token is `401 { success: false, message: "Unauthorized" }` | #0003 |
| A validation error is `400 { success: false, message: "Validation failed", errors: [{ field, message }] }` | #0005 |
| An unknown route answers with an HTML page, not JSON | #0004 |
| The server does not say which environment it is. The developer says it is staging. | #0001 |
| Money amounts come back as strings with 8 decimals (`"0.00000000"`) | #0027 |

## The real order for a new user

This is what the server enforced when we walked it.

| Step | Endpoint | What we sent | What came back | Proof |
|---|---|---|---|---|
| 1. Create account | `POST /auth/register` | email, firstName, lastName, businessName, phoneNumber (`+234...`), password (8+ characters) | `201`, `challengeId`, `resendAvailableIn: 60`. A 6 digit code is emailed, valid 10 minutes. | #0013 to #0017 |
| 2. Confirm email | `POST /auth/verify-email` | challengeId, email, code | `user { id, email, businessName }`, `accessToken`, `refreshToken`. The user is signed in from here. | #0018 |
| 3. Read profile | `GET /user/me` | token | `hasOnboarded: false`, `kycTier: "NONE"`, `kycStatus: "NOT_SUBMITTED"`, `emailTwoFactorEnabled: true`, a server made `username` and `emailAlias` | #0019 |
| 4. Finish onboarding | `POST /auth/complete-onboarding` | country, referralSource, primaryInterests (one or more of seven fixed values) | `data: null`; `hasOnboarded` becomes true | #0025, #0035, #0037, #0038 |
| 5. Set PIN | `POST /user/transaction-pin` | pin (exactly 6 digits) | `data: null`; `GET /user/transaction-pin/status` gives `isSet: true` | #0036, #0039, #0040 |
| 6. KYC, accounts, money | not walked yet | | | |

Allowed `primaryInterests`: `buy_rmb_with_ngn`, `best_rmb_rates`, `pay_alipay`, `pay_wechat`, `pay_china_bank`, `pay_suppliers_from_wallet`, `pay_suppliers_fast`.

## What a new account sees

| Screen | Endpoint | Result for a user with no KYC | Proof |
|---|---|---|---|
| Home | `GET /account/dashboard-summary` | One call with user, accounts (empty), virtualAccount (null), portfolioTotals for NGN, USD and CNY, monthlyStats, recentTransactions | #0027 |
| Wallets | `GET /account`, `GET /account/balances` | Empty lists. A new user has no wallets at all until an account is provisioned. | #0021, #0022 |
| Transactions | `GET /account/transactions` | `{ transactions: [], nextCursor: null }` (cursor paging) | #0029 |
| Limits | `GET /kyc/limits` | `tier: "NONE"`, `transactionsEnabled: false`, and the limits the next tier would give | #0023 |
| Verify identity | `GET /kyc/tier-1` | `canStart: true` | #0024 |

## Auth screens

| App screen | Endpoint | Fields | Status |
|---|---|---|---|
| Create account | `POST /auth/register` | see step 1 | walked |
| Email code | `POST /auth/verify-email` | challengeId, email, code | walked |
| Resend code | `POST /auth/resend-otp` | email, challengeId | fields proven (#0009), not walked |
| Log in | `POST /auth/verify` | email, password | walked (#0156). This is the login call; there is no `/auth/login`. It never signs the user in by itself: it answers `requiresTwoFactor: true` with a `challengeId` and emails a 6 digit sign-in code. A wrong password is `401 "Password is incorrect."` (#0155). |
| Login code | `POST /auth/verify-otp` | email, challengeId, code | walked (#0157). Returns `user`, `accessToken`, `refreshToken`. |
| Forgot password | `POST /auth/password-reset/request` | email | fields proven (#0010), not walked |
| Token refresh | `POST /auth/refresh` | refreshToken | walked (#0158). Returns a new access token and a new refresh token each time. |

## Tokens

| Fact | Proof |
|---|---|
| The access token is a JWT that lives 15 minutes | #0157 |
| The refresh token is an opaque string, replaced on every refresh | #0158 |
| The app must refresh quietly in the background, and keep only the newest refresh token | #0158 |

## Money flows (fields proven, not walked: the persona has no KYC and no money)

| App screen | Endpoints, in order | What the server needs | Proof |
|---|---|---|---|
| Convert | `GET /conversions/rate`, `GET /conversions/quote`, `POST /conversions` | Only NGN to CNY and CNY to NGN convert; every USD pair is refused. The quote gives a `quoteId` valid about 10 minutes. The convert call takes `quoteId`, `fromAccountId`, `toAccountId` and no PIN. | #0064 to #0073, #0117 to #0119 |
| Send | `POST /transfer/quote`, `POST /transfer` | The send call takes `quoteId` and `transactionPin`. The quote and recipient bodies could not be mapped: the server only says "Invalid input". | #0105 to #0116, #0120 |
| Bank list | `GET /transfer/institutions?country_iso_code=NG&page=1` | 169 banks for Nigeria, 10 per page | #0080, #0154 |
| Check an account name | `POST /kora/banks/resolve` | `bank`, `account`, and `currency` as `"NG"` (not `"NGN"`) | #0135, #0136 |
| Add money | `GET /paystack/virtual-account` | `404 "Virtual account has not been requested"` until one is requested; treat that as "not requested yet", not as an error | #0092 |
| Pay China | `POST /china-payments/beneficiaries`, `POST /china-payments/quote`, `POST /china-payments/execute` | Beneficiary type is ALIPAY, WECHATPAY or BANK_ACCOUNT. Execute also needs an uploaded proof document and the amount in CNY. | #0123 to #0134 |
| Upload a document | `POST /uploads/signature`, then upload to the returned URL | Returns a signed upload URL (folder `zolan/kyc`) | #0145 |

## Identity verification (tier 1)

| Step | Endpoint | What happens | Proof |
|---|---|---|---|
| 1. Check state | `GET /kyc/tier-1` | `canStart: true` when nothing is in progress | #0253 |
| 2. Start | `POST /kyc/tier-1/sessions` with `nin` and `consentGranted: true` | `201` with `referenceId`, `provider: "DOJAH"`, `status: "CREATED"` and a `widget` block (`appId`, `publicKey`, `widgetId`) | #0173, #0254 |
| 3. Widget | The phone opens Dojah's widget with the values from step 2 and the user completes it | not walked: needs a camera | |
| 4. Tell the server | `POST /kyc/tier-1/sessions/{referenceId}/completed` | `200` "Tier 1 verification submitted for confirmation." Status becomes `PROCESSING`, `providerStatus: "WidgetCompleted"`. The tier stays `NONE`: the call alone does not grant it (see GAPS E19). | #0305 |
| 5. Check state | `GET /kyc/tier-1` | After step 2: `canStart: false`, `canRetry: true`, `verification.status: "CREATED"`, tier still `NONE`. After step 4: status `PROCESSING`, tier still `NONE`, waiting for the provider's confirmation. | #0255, #0306 |

## What the server says without KYC

| Action | Answer | Proof |
|---|---|---|
| Get an account (`POST /account/provision` with `currency`) | `403 "KYC verification required to provision accounts"` | #0167, #0169 |
| Activate an account | `403 "KYC verification required to activate accounts"` | #0165 |
| Request a naira virtual account (`consent: true`) | `403 "Complete Tier 1 verification before requesting a virtual account."` with `code: "KYC_TIER_REQUIRED"` | #0168 |

## Codes, passwords and sessions (walked)

| Case | Answer | Proof |
|---|---|---|
| Resend a code too early | `429 "Please wait 60s before requesting another code."` | #0179 |
| Wrong code | `400 "Invalid code. Please try again."`; the right code still works after one wrong try | #0180, #0181 |
| After a resend | Only the new code works | #0213 to #0215 |
| Two factor off | Login returns tokens straight away with `requiresTwoFactor: false` | #0202 |
| Wrong current PIN | `409 "Current PIN is incorrect."` | #0192 |
| Wrong current password | `401 "Current password is incorrect."` | #0197 |
| Password reset | request (email code), verify (returns `resetToken`), complete | #0206 to #0208 |
| Log out | Send the refresh token in the body, or the session can be refreshed back to life | #0234 to #0240 |
| Log out everywhere | Ends the access token and the refresh token | #0243 to #0245 |
| Register a second time with a used email | `409 "An account with this email already exists."` with `code: "EMAIL_ALREADY_EXISTS"` | #0262, #0263 |
| Register with a phone another account uses | `201`: phone is not checked for uniqueness, only email is | #0264 |
| Log in with an unknown email | `404 "No account found with this email."` (reveals whether an email is a customer; see GAPS E16) | #0260 |
| Come back to a sign-up that never confirmed its email | Log in with the right password: `200` with `requiresEmailVerification: true` and a fresh `challengeId`, then confirm with the emailed code | #0269 |

## One account cannot reach another's data (checked)

| Action by the second account on the first account's resource | Answer | Proof |
|---|---|---|
| `PATCH` a China beneficiary that belongs to the other user | `404 "China beneficiary not found"` (scoped to the caller, no leak) | #0273 |
| `DELETE` the same beneficiary | `404 "China beneficiary not found"` | #0274 |
| `GET /user/search` for the other user by username, email or name | Empty list every time (see GAPS S7) | #0275 to #0278 |

## Not walked yet

The Dojah widget step and everything after it: getting an account, adding money, and the success side of convert, send and China payments. All of the money flows need a KYC tier and a balance first (see QUESTIONS.md, Q1 and Q2).
