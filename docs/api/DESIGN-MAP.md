# Design to API map

Every area of the new Zolan app design, set against the backend. Design source: the Figma file "Zolan Mobile App (Copy)", as it stood on 2026-11-30. Backend source: the live OpenAPI spec (223 paths) plus the real calls in [ENDPOINTS.md](ENDPOINTS.md) and [FLOW.md](FLOW.md). Mismatches are in [GAPS.md](GAPS.md).

How to read the tables:

- **proven**: we made a real call. The notes name the calls (like `#0157`) and say what was seen. Some are refusals or validation errors only (the test user has no KYC and no money), so "proven" does not always mean the success path is known.
- **listed**: the endpoint is in the spec and was never called.
- **none**: no endpoint found for this step.
- The spec is thin. It gives method, path and the source file name, and its request examples are generic placeholders (see GAPS D6). Nothing under "listed" has a known body or response.
- Design names, emails and addresses are placeholders in Figma. They appear here as "placeholder name" and similar.

## 1. Onboarding (intro and account type)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Intro slides "Send money to Asia", "Send money globally", "Send money across Africa", "Send and receive Stablecoins" with "Switch to Zolan Business" | none needed | none | Static content. Stablecoin claim: see Payout and GAPS S5. |
| Business slides "Pay suppliers anywhere", "See your rate before you pay", "Get paid in USD, GBP, and EUR", "Your team, your approvals" with "Switch to Zolan Individual" | none needed | none | Static content. It promises GBP and EUR accounts and team approvals; both have no endpoint (see sections 6 and 14). |
| Account type picker "Individual" or "Business Account", then "Wallet / Create account" or "Wallet / Welcome back" | `POST /auth/register` | proven | Calls #0013 to #0017. Register has no account type field, only a required `businessName`. How the server tells Individual from Business is unknown (GAPS B5). |

## 2. Create Account (Personal)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Create account" / "Enter your email address" | `POST /auth/register` | proven | Calls #0013 to #0018. Register needs email, names, phone, password and `businessName` in one call (GAPS B1, B2). |
| "Verify your email" / "Didn't receive a code? Resend" | `POST /auth/verify-email`, `POST /auth/resend-otp` | proven | Calls #0018, #0179, #0180, #0181, #0213. Resend has a 60 second wait. Only the newest code works. |
| "Nationality" / "Select Country" | `POST /auth/complete-onboarding` (`country`), `GET /locations/countries`, `GET /transfer/supported-countries` | proven | Calls #0037 to #0041, #0034. Country format is unknown (GAPS B4). `GET /locations/countries` was never called (listed). Onboarding also needs `referralSource` and `primaryInterests`, which the personal flow does not ask for (GAPS B3). |
| "Personal details" / "Select country code" | `POST /auth/register` (`firstName`, `lastName`, `phoneNumber`) | proven | Call #0013. Phone is sent as `+234...`. Country code picker is client side. |
| "Create password" / minimum 8, a number, a letter, a symbol | `POST /auth/register` (`password`) | proven | Calls #0013 to #0017. The server only checks 8 or more characters. The other three rules are unproven, so the app enforces them. |
| "Create a new PIN" / "Confirm your PIN" / "PIN created successfully" | `POST /user/transaction-pin`, `GET /user/transaction-pin/status` | proven | Calls #0036, #0039, #0040. PIN is exactly 6 digits. Confirm step is client side. |
| "Account created successfully" | none needed | none | Client screen. |

## 3. Create Account (Business)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Email, "Verify your email", "Nationality", password, PIN screens | Same as section 2 | proven | Same calls. The Business flow is a copy of the Personal flow with extra steps below. |
| "Business details" | `POST /auth/register` (`businessName`) | proven | Calls #0013, #0014. This is the first design step that collects a business name, so GAPS B1 is now met for Business only. The design shows no other business field here. |
| "Personal details" / "What do you want to do on Zolan?" | `POST /auth/complete-onboarding` (`primaryInterests`) | proven | Calls #0035, #0037. Server list is seven fixed values (FLOW.md). The design's option labels are not in the export, so the match is unchecked. |
| "Personal details" / "How did you hear about Zolan?" | `POST /auth/complete-onboarding` (`referralSource`) | proven | Calls #0035, #0037. Free text on the server. |
| Business account vs Individual account | none found | none | Nothing in register, onboarding or `/user/me` records an account type. `/user/me` has `roles: ["USER"]` (#0183). Question for the backend (GAPS B5). |

## 4. Login and passcode

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Welcome to Zolan" / "Enter your log in details to continue" / "Are you a new user? Create account" | `POST /auth/verify` | proven | Calls #0155, #0156. Always answers `requiresTwoFactor: true` and emails a code. |
| Sign-in code step | `POST /auth/verify-otp` | proven | Call #0157. The design has no screen for this code (GAPS F3). |
| "Welcome Back" / "Enter your passcode to log in" / Face ID | `POST /auth/refresh` | proven | Call #0158. The server has no login by PIN. The passcode would unlock a stored session (GAPS F6). Face ID is on the device. |
| "Not your account? Log out" | `POST /auth/logout` | proven | Calls #0234 to #0240. Must send the refresh token in the body (GAPS E7). |
| "Forgot Password ?" link | see section 5 | proven | |

## 5. Forgot Password

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Forgot Password" (email) | `POST /auth/password-reset/request` | proven | Call #0206. One neutral answer for any email. |
| "Verify your email" / "Didn't receive a code? Resend" | `POST /auth/password-reset/verify` | proven | Call #0207. Returns `resetToken`. The request call returns no `challengeId` and no wait time, so "Resend" means calling request again (not tried). |
| "Enter new password" / "Minimum of 8 characters" | `POST /auth/password-reset/complete` | proven | Call #0208. Needs `confirmPassword` equal to `newPassword`. |
| "New password created successfully" / "Your transaction PIN is ready." | none needed | none | Client screen. The copy mentions the PIN, but a reset does not touch the PIN. |

## 6. Home (Personal): header, wallets, accounts, add money

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Hi, placeholder name" / "Total Balance" / "$40,000.00" | `GET /account/dashboard-summary`, `GET /account/portfolio-balance` | proven | Calls #0027, #0043 to #0045. Totals come per currency (NGN, USD, CNY). There is no single total across wallets. |
| Wallet cards (NGN, USD, GBP, EUR) | `GET /account`, `GET /account/balances` | proven | Calls #0021, #0022. A new user has no wallets until one is provisioned (GAPS S6). |
| "Your KYC is Incomplete" / "Start Verification" / "Wallet / Verify your account" | `GET /kyc/limits`, `GET /kyc/tier-1`, `GET /user/me` | proven | Calls #0023, #0024, #0183. Tier shown in `kycTier`. See section 9 for the verification itself. |
| "Enter your BVN" / "Wallet / Success" / "NGN Account details" | `POST /paystack/virtual-account` (`consent`), `GET /paystack/virtual-account`, `GET /paystack/virtual-account/provider` | proven | Calls #0092, #0093, #0166, #0168. Server takes `consent: true` and tier 1, no BVN (GAPS F9). Only the 403 refusal was seen. |
| "Request for USD account" / "Wallet / Success" / "USD Account details" | `POST /account/provision` (`currency`), `GET /account` | proven | Calls #0164, #0167, #0169. 403 until KYC. Account number and bank fields on the success side are unproven. |
| "Request for GBP account" and "Request for EUR account" with Success and details screens | `POST /account/provision` | none | Every currency list in the API names NGN, USD and CNY only (#0042, #0063). GBP and EUR are not accepted anywhere we looked (GAPS S15). |
| "Add Money" / "Bank Transfer" (NGN) | `GET /paystack/virtual-account` | proven | Call #0092. 404 "not requested yet" is the empty state. |
| "Add Money" for USD, GBP, EUR | `POST /account/{id}/fund/quote`, `POST /account/{id}/fund` | listed | Never called. Bodies unknown. The spec's example for the quote shows `amount`, `currency`, `reference`. |
| "No transactions" / "Your transaction will appear here" | `GET /account/transactions` | proven | Calls #0029, #0051. Empty list only. Item shape unproven. |
| A transaction row "+placeholder amount" and its detail view | `GET /account/transactions`, `GET /conversions/{id}`, `GET /transfer/{transferId}`, `GET /china-payments/{id}` | listed | Item shape is unproven (the test user has no history). |
| "Filters" / "Currency" / "Type" / "Date" | `GET /account/transactions` (`currency`, `type`, `status`) | proven | Calls #0052, #0054 to #0061. `type=TRANSFER` and `type=DEPOSIT` return 500. A junk `currency` is ignored. The date parameter name is unknown (`dateFrom` and `startDate` were ignored). GAPS M4. |
| "Rewards" (header icon) | none | none | See section 11. |

## 7. Convert (60 second rate lock)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Amount entry, "Balance: placeholder amount", "Insufficient balance" | `GET /conversions/rate`, `GET /conversions/estimate` | proven | Calls #0066, #0067, #0072. Only NGN to CNY and CNY to NGN work (GAPS M1). Estimate and quote rates disagree (GAPS E5). Balance check is client side. |
| "60 second timer" | `GET /conversions/quote` | proven | Call #0073. The quote returns `quoteId` and `expiresAt` 30 minutes out (call at 07:27:40Z, expires 07:57:40Z). The design locks the rate for 60 seconds (GAPS M5). |
| Confirm and PIN | `POST /conversions` | proven | Calls #0117 to #0119. Body is `quoteId`, `fromAccountId`, `toAccountId`, with no PIN (GAPS M2). Success response unseen. |
| "Conversion successful" | none needed | none | Client screen. |

## 8. Withdraw to bank

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Withdraw" as a feature | none found | none | No endpoint is named withdraw or payout for a consumer. The nearest are `POST /transfer/quote` and `POST /transfer`, whose bodies are unknown (GAPS S11, M3). |
| "Select bank account" / "No bank account" / "You haven't added a bank account" | `GET /transfer/recipients` | proven | Call #0078. Empty list only. Item shape unproven. |
| "Add your bank account" / "Select bank" | `GET /paystack/banks`, `GET /transfer/institutions` | proven | Calls #0091 (280 banks), #0080 (169 for NG). `GET /kora/banks` returns 500 (#0090). |
| Account name check after typing a number | `POST /kora/banks/resolve` | proven | Calls #0135, #0136. Needs `bank`, `account`, `currency: "NG"`. Only validation errors seen. |
| Save the bank account | `POST /transfer/recipients` | proven | Calls #0105 to #0115. Every guess at `payeeType` was rejected (GAPS M3). |
| Amount, then "Transfer successful! You have withdrawn" | `POST /transfer/quote`, `POST /transfer` | proven | Calls #0104 to #0107, #0116, #0120. `POST /transfer` takes `quoteId` and `transactionPin`. Quote body unknown. |

## 9. Home (Personal): personal KYC form

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Takes the user to the third party KYC" | `GET /kyc/tier-1`, `POST /kyc/tier-1/sessions`, `POST /kyc/tier-1/sessions/{referenceId}/completed` | proven | Calls #0173, #0253 to #0255, #0305, #0306. Needs NIN and consent, returns Dojah widget values (GAPS F7). The tier is not granted by the "completed" call (GAPS E19). |
| "Personal and Employment Information": "Employment Status", "Nationality", "Monthly Income" | none found | none | `POST /kyc/draft` takes a free `data` object and `currentStep` (#0174), so it could hold these. No field names exist. GAPS S8. |
| "Source of Funds" (yes, amount), "How do you receive these funds?" | none found | none | The server's only source of funds field is a business enum on `POST /kyc/submit` (#0175). |
| "Source of Funds Documents" (upload) | `POST /uploads/signature` | proven | Call #0145. Signed Cloudinary upload, folder `zolan/kyc`. No endpoint says where the file is attached. |
| "Source of Wealth", "Primary Source of Wealth", "Years Earning from Primary Source" | none found | none | GAPS S8. |
| "Intended Use of Zolan", "Primary Purpose of Using Zolan" | none found | none | Onboarding `primaryInterests` is a different, fixed list (#0035). GAPS S8. |
| "Expected Monthly Transaction Volume", "Average Transaction Amount", "Expected Transaction Frequency" | none found | none | `POST /kyc/submit` has a `monthlyVolume` band, for business only (#0175). GAPS S8. |
| "Who Are You Transacting For?", "Who Do You Usually Send Funds To?", "Primary Transfer Purpose" | none found | none | China beneficiaries carry `recipientRelationship` (SELF, SPOUSE, PARENTS, SONS_AND_DAUGHTERS, #0230) and China execute has `paymentPurpose` (#0124). Neither is a KYC field. GAPS S8. |
| Tier 2 (address and proof of address) | `GET /kyc/tier-2`, `PUT /kyc/tier-2/draft`, `POST /kyc/tier-2/submit` | proven | Calls #0095, #0176, #0177. No design screen collects an address for KYC (GAPS F2). |

## 10. Rates

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Rates list with "Global", "Africa", "Asia" tabs | `GET /transfer/rates`, `GET /transfer/supported-countries` | proven | Calls #0031, #0034. 132 pairs, all against USD, some six weeks old. No region field, so the app groups countries itself (GAPS M6). |
| "¥1 = ₦195" | `GET /china-payments/rate`, `GET /conversions/rate` | proven | Calls #0089, #0066, #0067. Returns a number with many decimals. |
| "Send to which currency?" / "Recent" | `GET /transfer/supported-currencies`, `GET /transfer/supported-countries` | proven | Calls #0033, #0034. 241 currencies including crypto codes. "Recent" has no endpoint and would be kept on the phone. |
| "Payouts to Kenya are coming soon" | none | none | A client side flag. Not in any endpoint we saw. |

## 11. Rewards, referrals and support

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Rewards" (home header) | none found | none | No rewards path in the spec. GAPS S12. |
| "REFERRED SIGNUPS" / "No referrals" / "Invite your friends" | none found | none | No referral code, link or list. Register has no referral field (#0013). `referralSource` is "how did you hear", not a referral. GAPS S12. |
| "Support" | none found | none | Nothing in the spec. GAPS S13. |

## 12. Payout (rebuilt flow, section 3833)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Who are you sending to?" / "No recipient" / "All recipient" / "More" | `GET /transfer/recipients`, `GET /china-payments/beneficiaries` | proven | Calls #0078, #0088, #0223, #0231. Two separate lists: general recipients (empty, shape unknown) and China beneficiaries (full shape known). |
| "Select their currency" with "Popular Currency", "Stablecoin", "Global", "Asia", "Africa", and search "Result" | `GET /transfer/supported-currencies`, `GET /transfer/supported-countries` | proven | Calls #0033, #0034. No stablecoin group, no popular flag. GAPS S5, M6. |
| "Recipient country" | `GET /transfer/supported-countries-for-address`, `GET /locations/countries` | proven | Call #0079 (250 countries). `GET /locations/countries` is listed only. |
| "Recipient type", "Payment type" | `POST /transfer/recipients` (`payeeType`) | proven | Calls #0105 to #0115. Valid `payeeType` values are unknown (GAPS M3). For China the type is ALIPAY, WECHATPAY or BANK_ACCOUNT (#0123 to #0131). |
| "Bank name" (list such as "Bank of China", "Bank of Shanghai", "UBS") | `GET /china-payments/banks`, `GET /transfer/institutions` | proven | Calls #0087 (737 China banks), #0080. |
| "Account Type" / "Savings" / "Checking" | none found | none | No beneficiary field named account type in the China endpoints (#0129 to #0131). The general recipient body is unknown. |
| "Network" (stablecoin recipient), "Select Network" | none found | none | GAPS S5. |
| "Save beneficiary" | `POST /china-payments/beneficiaries`, `POST /transfer/recipients` | proven | Calls #0222, #0229, #0230 (China, works), #0105 to #0115 (general, blocked). |
| "Amount to Send" / "Balance: placeholder amount" / "Insufficient balance" | `POST /china-payments/quote`, `POST /transfer/quote` | proven | Calls #0122, #0125, #0232, #0233 (China, 404 without a wallet), #0104 to #0107 (general). China quote takes `sourceAccountId` and `recipientAmountCny`. |
| "Select balance" / "Cash" / "Stablecoin" | `GET /account/balances` | none | There is no stablecoin balance (GAPS S5). "Cash" is the fiat wallets. |
| "Review Transaction" | `POST /china-payments/{id}/review` | listed | Never called. The China flow in the spec has more steps than the design shows: create, details, recipient, invoice, review, submit, receipt (GAPS F1). |
| "Enter your PIN to approve transaction" | `POST /transfer` (`transactionPin`) | proven | Calls #0116, #0120, #0141. `POST /china-payments/execute` lists no PIN field (#0124, #0132 to #0134, GAPS M7). |
| "Transfer successful!" / "Transaction successful" | `POST /transfer`, `POST /china-payments/execute` | proven | Calls #0120 (transfer, 400 only), #0124, #0132 to #0134 (China, 400 only). Success bodies unseen. |
| "Transaction failed" | `GET /china-payments/{id}`, `GET /transfer/{transferId}` | listed | Status fields are unknown. |
| Invoice and receipt for a China payment | `POST /china-payments/{id}/invoice`, `GET /china-payments/{id}/receipt` | listed | No design screen. Execute also needs a proof document (#0124). |

## 13. Account (Personal)

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Header: placeholder name and placeholder email | `GET /user/me` | proven | Call #0183. |
| "PERSONAL DETAILS", "CONTACT DETAILS" (view and edit) | `GET /user/me`, `PATCH /user/profile` | proven | Calls #0182, #0183, #0190. Names, username and phone are editable. `dateOfBirth`, `country` and `email` are ignored (GAPS E13). |
| "RESIDENTIAL ADDRESS" / "Address" | none found | none | `/user/me` has no address (#0183). The only address fields are on China payout sender (#0219) and tier 2 draft (#0176). GAPS S14. |
| "Choose Photo" (profile picture) | none found | none | `/user/me` has no photo field. `POST /uploads/signature` (#0145) could host a file but nothing stores it on the profile. GAPS S14. |
| "No Beneficiary" / "Your recipent will appear here" / "More" (edit, delete) | `GET`, `PATCH`, `DELETE /china-payments/beneficiaries`, `DELETE /transfer/recipients/{recipientId}` | proven | Calls #0223 to #0228 for China (edit is a full replace, #0224). General recipient delete is listed only. |
| "Change Password" / "Minimum of 8 characters" | `PATCH /auth/password` | proven | Calls #0196, #0197. Other sessions stay alive (GAPS E12). |
| Change PIN: "Enter your current PIN", "Create a new PIN", "Confirm your PIN" | `PATCH /user/transaction-pin` | proven | Calls #0192 to #0194. Wrong current PIN is 409. Confirm step is client side. |
| Bank accounts: "No bank account", add, "Bank account / number / bank / placeholder name" | `GET /transfer/recipients`, `POST /transfer/recipients` | proven | Same calls and blocker as section 8 (GAPS M3). |
| "Log out?" / "Are you sure you want to log out?" | `POST /auth/logout` | proven | Calls #0234 to #0240. Send the refresh token. |
| "Delete account?" | none found | none | GAPS S4. The design now has this screen. |
| Trusted devices, notifications list, statement export | none found | none | The screens with no label text in the export could hold these. GAPS S1 to S3 stay open. Confirm with the designer. |

## 14. Account (Business) and team

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| Header: business name and business email | `GET /user/me` (`businessName`) | proven | Calls #0019, #0183. There is no separate business email on the user. `businessEmail` exists on `POST /kyc/submit` (#0175). |
| "BUSINESS DETAILS" / "RESIDENTIAL ADDRESS" / "CONTACT DETAILS" | `PATCH /user/profile`, `GET`, `PATCH /merchant/details` | proven | `businessName` is ignored by `PATCH /user/profile` (#0186). `/merchant/details` is listed only and belongs to the merchant side (see the merchant section). |
| Business logo "Choose Photo" | `POST /merchant/details/logo-upload-signature` | listed | Merchant side only. Never called. |
| "No teams" / "You haven't added a team member" | none found | none | No team or member endpoint in the 223 paths. GAPS S9. |
| "Team member" / placeholder name / "Admin" | none found | none | GAPS S9. |
| "Edit team member" / "Role" with permissions "View account balance", "View transactions", "Initiate transfers", "Approve transfers", "Add recipients", "Manage team members", "Assign roles" | none found | none | No roles or permissions endpoint. `/user/me` has `roles: ["USER"]` only (#0183). The nearest paths are `/kyc/tier-3/people`, which are the owners and directors for KYB, not app users. GAPS S9. |
| "Approve transfers" (a second person approves) | none found | none | No approval step on `POST /transfer` or `POST /china-payments/execute`. `/risk-operations` is a fraud information request (#0098). GAPS S10. |
| Beneficiaries, Change Password, Change PIN, bank accounts, log out, "Delete account?" | same as section 13 | proven | Identical screens to Personal. |

## 15. Home (Business) and KYB

| Design screen or step | Endpoint(s) | Evidence | Notes |
|---|---|---|---|
| "Hi, business name" / "Rewards" / wallets / transactions | same as section 6 | proven | Same calls. |
| "Complete your KYB" / "Verify" | `GET /kyc/tier-3`, `GET /kyc/draft`, `GET /kyc/limits` | proven | Calls #0094, #0096, #0023. Tier 3 `canStart` is false for tier NONE. It is unclear if KYB is tier 3 or the business form on `POST /kyc/submit` (GAPS F2). |
| Checklist: "Business information", "Business Address", "Business Document", "Team" | `POST /kyc/tier-3/start`, `PUT /kyc/tier-3/business`, `PUT /kyc/tier-3/documents`, `POST /kyc/tier-3/people`, `PUT /kyc/tier-3/declaration`, `POST /kyc/tier-3/submit` | listed | Never called. Bodies unknown. |
| "Enter your business information": "Company Type" | `POST /kyc/submit` (`businessType`), `GET /kyc/cac/lookup` (`company_type`) | proven | Calls #0097, #0175. Two different lists: six `businessType` values and five CAC `company_type` values. |
| "Industry" | `POST /kyc/submit` (`industry`) | proven | Call #0175. Fifteen fixed values. The design's list is not in the export. |
| "Annual Turnover" | none found | none | Server has `monthlyVolume` bands only. GAPS B6. |
| "Primary Source of Income" | `POST /kyc/submit` (`sourceOfFunds`) | proven | Call #0175. Six fixed values. |
| "Monthly transaction volume" | `POST /kyc/submit` (`monthlyVolume`) | proven | Call #0175. Five bands. |
| "Expected number of payouts per month" | none found | none | GAPS B6. |
| "Enter your business address" | `POST /kyc/submit` (`streetAddress`, `city`, `state`, `postalCode`, `country`), `GET /locations/countries/{countryCode}/states` | proven | Calls #0175, #0102. |
| "Upload business document" / "Choose File" | `PUT /kyc/tier-3/documents`, `POST /uploads/signature` | proven | Call #0145 for upload. `POST /kyc/submit` wants three files: `cacCertificateUrl`, `utilityBillUrl`, `memartUrl` (#0175). The design shows one upload step. GAPS B6. |
| "Who owns or controls this business?" with "Gender" | `POST /kyc/tier-3/people`, `PUT` and `DELETE /kyc/tier-3/people/{personId}`, `representatives` on `POST /kyc/submit` | listed | Shapes unknown. No known `gender` field. |
| Owner permission checkboxes ("View account balance", "Initiate transfers", "Approve transfers", "Add recipients", "Manage team members", "Assign roles") on the owner step | none found | none | Mixes the KYB owner list with app permissions. GAPS S9. |
| Invite a person to verify their own identity | `POST /kyc/tier-3/people/{personId}/invitations`, `GET /verification/tier-3/{token}`, `POST /verification/tier-3/{token}/session` | listed | No design screen for the invite or the public link (GAPS F2). |
| Fields the server needs that the design does not collect | `POST /kyc/submit` (`rcNumber`, `tinNumber`, `tradingName`, `businessDescription`, `businessEmail`, `pepDeclaration`, `termsDeclaration`, `phoneVerified`) | proven | Call #0175. GAPS B6. |
| "Wallet / Verification completed" | `GET /kyc/tier-3` | listed | Status field names unknown. |

## Merchant is not the Business account (judged from the spec)

The 74 `/merchant/*` paths are a separate product for outside companies. The spec text points that way:

- Its own sign-in and token family: `/merchant/auth/sign-in`, `/merchant/auth/refresh`, `/merchant/auth/verify-otp`. Its own security schemes: an integration API key (`zsk_`), a widget session (`zws_`) and a widget customer token (`zwc_`).
- `/merchant/integration/*` creates and rotates API keys and opens widget sessions, including an SSO link. This is how a company embeds Zolan in its own site.
- `/merchant/widget/*` is an embeddable widget with its own customer register, sign-in, PIN, KYC tiers, China payments and virtual account. These are "widget customers", copies of the consumer endpoints under another token.
- `/merchant/dashboard/*` is overview, transactions, export and password for the company's staff.
- `/internal/merchants/{userId}/promote` is staff only. A user is promoted to a merchant by Zolan staff, not by signing up as a Business.

There is no team, role, permission, approval or KYB path under `/merchant/*`. The app's Business account (KYB, team roles, approvals) does not map onto it. KYB maps closer to `/kyc/tier-3/*` and `/kyc/submit`.

Still a question for the backend: does registering as Business in the app create a merchant row, or is a Business account only a normal user with `businessName` (GAPS F10)? The spec does not say. No `/merchant/*` call was made.

## Summary

| Area | Coverage | Biggest blocker |
|---|---|---|
| 1. Onboarding | partial | No account type field to tell Individual from Business (B5). |
| 2. Create Account (Personal) | partial | Register wants everything in one call plus `businessName` (B1, B2, B3). |
| 3. Create Account (Business) | partial | Same order problem. Account type is not stored anywhere we can see (B5). |
| 4. Login and passcode | partial | Emailed login code has no screen (F3). No PIN login (F6). |
| 5. Forgot Password | full | None. Resend wait is untried. |
| 6. Home (Personal) | partial | No wallets until KYC. GBP and EUR accounts have no endpoint (S15). |
| 7. Convert | partial | Only NGN and CNY convert (M1). 60 second lock vs a 30 minute quote (M5). |
| 8. Withdraw to bank | partial | Send bodies unknown (M3). No dedicated withdraw endpoint (S11). |
| 9. Personal KYC form | partial | Dojah step works, but the whole personal form has no endpoint (S8). |
| 10. Rates | full | Region tabs are client side (M6). Rates can be weeks old. |
| 11. Rewards, referrals, support | none | No endpoint for any of the three (S12, S13). |
| 12. Payout (rebuilt) | partial | General recipient and quote bodies unknown (M3). No stablecoin network or balance (S5). No PIN on China execute (M7). |
| 13. Account (Personal) | partial | No address, photo or delete account (S4, S14). |
| 14. Account (Business) and team | none | No team, roles or approvals endpoint (S9, S10). |
| 15. Home (Business) and KYB | partial | KYB path unclear between tier 3 and `/kyc/submit`. Annual turnover and payouts per month have no field (B6). |
