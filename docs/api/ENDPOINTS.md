# Zolan API endpoint reference

Built from real calls to the staging server on 2026-11-16. The Swagger docs show every response as an empty `data: {}`, so this file records what actually came back. Call numbers like `#0052` refer to entries in `docs/api/log/calls.jsonl` (field `n`) and `docs/api/log/2026-11-16.md`.

Test persona: registered, email verified, onboarded, transaction PIN set. No KYC, no accounts, no money. Every list below was therefore empty or near empty, so item shapes for user data (transactions, conversions, transfers, recipients, beneficiaries) are unproven unless stated.

Base path: `/api/v1`. Auth: `Authorization: Bearer <access token>`. Call counts: calls #0042 to #0154 were made in this sweep.

Envelopes:

- Success: `{success: true, message, data}`
- Error: `{success: false, message, errors: [{field, message}]}`. The `errors` array exists only for validation (400). A 500 has only `{success:false, message:"Internal server error"}`.
- Validation errors name the field and the rule, for example `Invalid option: expected one of "NGN"|"USD"|"CNY"`, `Too small: expected string to have >=1 characters`, `Invalid UUID`.
- Money values come back as strings with 8 decimals (`"0.00000000"`). Rates in `/conversions/rate` and `/china-payments/rate` come back as JSON numbers.

Supported currencies for account and conversion endpoints: `NGN`, `USD`, `CNY` (proven by #0042, #0063).

## Account

### GET /account/portfolio-balance
Auth: yes. Query: `currency` (required, `NGN` | `USD` | `CNY`). Without it: 400 (#0042).

Response `data`: `{currency: "NGN", totalBalance: "0.00000000"}` (string). Status: 200 for all three currencies (#0043, #0044, #0045), 400 when missing (#0042).

### GET /account/monthly-stats
Auth: yes. Query: `month` (required, string `YYYY-MM`, for example `2026-11`). `currency` is optional and defaults to `NGN` (#0047 returned NGN, #0049 with `currency=USD` returned USD).

Response `data`: `{month: "2026-11", currency: "NGN", totalSent: "0.00000000", totalReceived: "0.00000000"}`.

Errors: missing `month` gives `expected string, received undefined` (#0046). Bad format gives `month must be in YYYY-MM format` (#0048). Allowed `currency` values were not probed (unproven, likely the same three).

### GET /account/transactions
Auth: yes. Query (all optional): `cursor`, `limit`, `type`, `status`, `currency`.

Response `data`: `{transactions: [], nextCursor: null}` (#0051). Item shape unproven (persona has none). Pagination is cursor based: pass `nextCursor` back as `cursor` (unproven, inferred from the field name).

Filter behaviour:

| Param | What happened | Calls |
|---|---|---|
| `limit=abc` | Ignored, 200 | #0053 |
| `currency=zzz` | Ignored, 200 | #0056 |
| `status=zzz` | 500 | #0055 |
| `status=COMPLETED`, `status=PENDING` | 200 | #0057, #0058 |
| `type=zzz` | 500 | #0054 |
| `type=CONVERSION` | 200 | #0060 |
| `type=TRANSFER`, `type=DEPOSIT` | 500 | #0059, #0061 |
| `cursor`, `dateFrom`, `startDate` with `zzz` | Ignored, 200 | #0052 |

So `type` and `status` are validated by the database, not by the API. A wrong value gives a 500 with no hint. The full allowed list is unknown (unproven). Known good: `status` COMPLETED, PENDING; `type` CONVERSION. Known bad `type`: TRANSFER, DEPOSIT.

## Conversions

### GET /conversions
Auth: yes. Response `data`: `[]` (plain array, no pagination wrapper) (#0062). Item shape unproven.

### GET /conversions/rate
Auth: yes. Query: `from`, `to` (both required, `NGN` | `USD` | `CNY`) (#0063).

Only NGN and CNY pairs are supported, in both directions:

| Pair | Result | Call |
|---|---|---|
| NGN to USD | 400 `Unsupported currency pair.` (field is empty string) | #0064 |
| USD to NGN | 400 same | #0065 |
| NGN to CNY | 200 | #0066 |
| CNY to NGN | 200 | #0067 |
| USD to CNY | 400 same | #0068 |
| CNY to USD | 400 same | #0069 |

Response `data` on 200: `{from: "NGN", to: "CNY", rate: 0.00465441, available: true, supportedPairs: ["NGN_CNY", "CNY_NGN"]}`. For CNY to NGN the rate was `214.85` (#0067). `rate` is a number here. `supportedPairs` is the list an app can use to decide which conversions to offer. Response time about 1250 to 1350 ms.

### GET /conversions/estimate
Auth: yes. Query: `from`, `to` (`NGN` | `USD` | `CNY`), `amount` (number, must be greater than 0) (#0070, #0074 gives `Too small: expected number to be >0`).

Response `data` (#0072): `{quoteId: null, from: "NGN", to: "CNY", fromAmount: "100000.00000000", feeAmount: "0.00000000", totalAmount: "100000.00000000", netFromAmount: "100000.00000000", toAmount: "449.74100000", rate: "0.00449741", expiresAt: null}`. About 1400 ms.

Note the rate here (0.00449741) differs from `/conversions/rate` and `/conversions/quote` (0.00465441). See Surprises.

### GET /conversions/quote
Auth: yes. Same query as estimate: `from`, `to`, `amount` (#0071).

Response `data` (#0073): same fields as estimate, but `quoteId` is a UUID (`140a0aa5-...`) and `expiresAt` is set (`2026-11-16T07:57:40.585Z`, about 10 minutes after the call, unproven exact length). This is a GET that creates a quote, so it is not purely read-only. About 1700 ms. Quote with an unsupported pair was not tried (unproven).

### POST /conversions
Auth: yes. Body fields, all strings, all required (#0117 to #0119):

| Field | Rule |
|---|---|
| `quoteId` | UUID (`Invalid UUID` otherwise) |
| `fromAccountId` | string, at least 1 character |
| `toAccountId` | string, at least 1 character |

No PIN field is requested. A stray `transactionPin` in the body was ignored (#0119). Status seen: 400 only. Success response unproven.

## Transfer

### GET /transfer
Auth: yes. Response `data`: `[]` (plain array) (#0075). Item shape unproven.

### GET /transfer/fx-quote
Auth: yes. Always answered 500 `Internal server error`, with no params (#0076) and with four guessed param sets (#0081 to #0085: `from/to/amount`, `sourceCurrency/targetCurrency/amount`, `currency/amount`, snake_case variants). The required params are not known. Treat as broken or undiscovered (unproven).

### GET /transfer/institutions
Auth: yes. Query: `country_iso_code` (required, two letter code such as `NG`). Without it: 400 with a message and no `errors` array: `{"success":false,"message":"country_iso_code is required"}` (#0077). Pagination: `page` works (#0154, page 2 returned a different set). The page size param name is unknown (`items_per_page` is the response field, unproven as a param).

Response `data` (#0080): `{items: [...], items_per_page: 10, page: 1, total_items: 169, total_pages: 17}`. For `NG` there are 169 institutions over 17 pages. About 1400 to 1600 ms.

Item fields: `id` (UUID), `name` ("SPARKLE"), `country_iso_code` ("NG"), `currency` ("NGN" or "USD"), `account_number_type` ("bank_account_number"), `min_amount` (number), `max_amount` (number, 7500000), and optionally `address`, `swift_code` ("CBNINGLG") and `prefill` (`bank_address_line_1`, `bank_city`, `bank_country`, `bank_name`, `bank_postal_code`, `bank_state`, `bic`, `institution_id`). On page 1, 9 of 10 were USD institutions with `min_amount` and `max_amount` of 0, and only one NGN item.

### GET /transfer/recipients
Auth: yes. Response `data`: `[]` (#0078). Item shape unproven.

### GET /transfer/supported-countries-for-address
Auth: yes. Response `data`: `{countries: [...]}` (#0079). 250 countries, 5308 states in total. Item: `{iso_code: "AF", name: "Afghanistan", states: [{code: "BDS", name: "Badakhshan"}]}`. About 1270 ms, large body.

### GET /transfer/rates (from #0031)
Response `data`: `{items: [...]}`, 132 items, all `pair_type: "fiat"`. Item: `{currency_pair: "ARS_AR_USD_US", direction: "ARS_USD", from_currency: "ARS", from_currency_name: "argentine-peso", pair_type: "fiat", rate: "0.000657151118", timestamp: "2026-11-16T07:20:03.159411Z", to_currency: "USD", to_currency_name: "USD"}`. Rates are quoted against USD. Directions that involve our currencies: `NGN_USD`, `USD_NGN`, `CNY_USD`, `USD_CNY`, `CNGN_USD`, `USD_CNGN`. Some timestamps are weeks old (`2026-10-06`). Took 2002 ms.

### GET /transfer/supported-currencies (from #0033)
Response `data`: `{items: [...]}`, 241 items. Item: `{currency_pair: "AAVE_XX_USD_US", from_currency: "AAVE", from_currency_name: "AAVE", to_currency: "USD", to_currency_name: "USD"}`. Includes crypto codes (AAVE, ADA, ALGO). Took 2482 ms.

### GET /transfer/supported-countries (from #0034)
Response `data`: `{countries: [...]}`, 91 items, 85 of them with a currency. Item: `{currency_code: "NGN", iso3_code: "NGA", iso_code: "NG", name: "Nigeria"}`. `currency_code` is `null` for some (AUS, CAN, JPN, NZL, URY). Took 1369 ms.

### POST /transfer/quote
Auth: yes. Every probe answered 400 `{field: "", message: "Invalid input"}` with no field names (#0104, #0107, #0152, #0153). The body looks like a union and Zod hides the options. Required fields are not known (unproven). `payeeType` was tried here and did not change the error.

### POST /transfer/recipients
Auth: yes. Body is a union keyed by `payeeType`. Empty body gives `{field: "payeeType", message: "Invalid input"}` (#0105). These values were all rejected: `zzz`, `INDIVIDUAL`, `individual`, `BANK`, `bank_account`, `BUSINESS`, `PERSONAL`, `bank_account_number` (#0106, #0108 to #0115). The valid `payeeType` values are not known (unproven). A body with `type`, `name`, `institutionId`, `accountNumber`, `currency`, `countryIsoCode` gave the same error (#0112).

### POST /transfer
Auth: yes. Required (#0116, #0120, #0121):

| Field | Rule |
|---|---|
| `quoteId` | string, must be a UUID |
| `transactionPin` | string, at least 4 characters per this endpoint (but the PIN is exactly 6 digits elsewhere, see User) |

Only these two fields were reported. Extra fields (`recipientId`, `narration`) were not complained about. Success response unproven.

## China payments

### GET /china-payments
Auth: yes. Response `data`: `{items: [], page: 1, pageSize: 10, total: 0, totalPages: 1}` (#0086). Pagination params are probably `page` and `pageSize` (unproven, not tried).

### GET /china-payments/banks
Auth: yes. Response `data`: plain array of 737 `{code: "01030000", name: "Agriculture Bank Of China"}` (#0087). No pagination. Same bank name can appear under several codes. Took 1983 ms.

### GET /china-payments/beneficiaries
Auth: yes. Response `data`: `[]` (#0088). Item shape unproven.

### GET /china-payments/rate
Auth: yes. No params needed. Response `data`: `{ngnPerCnyRate: 214.85000247077502}` (#0089). Number with many decimals. 1530 ms.

### POST /china-payments/quote
Auth: yes. Required (#0122, #0125): `sourceAccountId` (string, at least 1 character), `recipientAmountCny` (number, greater than 0). Success response unproven.

### POST /china-payments/beneficiaries
Auth: yes. Required for every type: `recipientType` (`ALIPAY` | `WECHATPAY` | `BANK_ACCOUNT`), `firstName`, `lastName` (each at least 1 character) (#0123, #0126 to #0131).

Extra fields by type:

| recipientType | Extra required fields | Calls |
|---|---|---|
| `ALIPAY` | `accountIdentifier` | #0130 |
| `WECHATPAY` | `accountIdentifier` | #0131 |
| `BANK_ACCOUNT` | `bankCode`, `bankName`, `bankBranch`, `provinceCity`, `accountIdentifier` | #0129 |

Messages for these look like `bankCode is required` (plain text, not the Zod style). Whether ALIPAY and WECHATPAY also have an account id type field is unproven (execute has one, see below). Success response unproven.

### POST /china-payments/execute
Auth: yes. Always required (#0124, #0132): `sourceAccountId`, `paymentPurpose` (strings, at least 1 character), `recipientAmountCny` (number, greater than 0), `recipientType`, and five proof-of-document fields: `url` (valid URL), `publicId`, `originalFilename`, `mimeType` (strings), `bytes` (number, greater than 0). These five match an uploaded file from `/uploads/signature` (Cloudinary style names).

`recipientType` is a union. With `zzz` the error is just `Invalid input` (#0132). Known values and their extra fields:

| recipientType | Extra required fields | Calls |
|---|---|---|
| `ALIPAY` | `beneficiaryName`, `recipientFirstName`, `recipientLastName`, `recipientAccountIdType` (one of `MOBILE`, `EMAIL`, `USERNAME`, `QR`) | #0133 |
| `BANK_ACCOUNT` | `beneficiaryName`, `bankCode`, `bankName`, `bankBranch`, `accountNumber`, `provinceCity` | #0134 |

`WECHATPAY` was not probed here (unproven, likely like ALIPAY). Note `BANK_ACCOUNT` uses `accountNumber` here but `accountIdentifier` on the beneficiary endpoint. Success response unproven.

## Banks and virtual accounts

### GET /kora/banks
Auth: yes. Answered 500 `Internal server error` (#0090). Not usable on staging right now.

### POST /kora/banks/resolve
Auth: yes. Required (#0135, #0136): `bank` (string), `account` (string), `currency` (the only allowed value is `"NG"`, error `Invalid input: expected "NG"`). Note `currency` takes the country code `NG`, not `NGN`. Success response unproven (no real account number was sent).

### GET /paystack/banks
Auth: yes. Response `data`: plain array of 280 `{code: "044", name: "Access Bank"}` (#0091). Codes are strings and vary in length (`044`, `51455`, `090629`). 1200 ms.

### GET /paystack/virtual-account
Auth: yes. 404 `{"success":false,"message":"Virtual account has not been requested"}` when none was requested (#0092). The app should treat 404 here as "not yet requested", not as a failure.

### GET /paystack/virtual-account/provider
Auth: yes. Response `data`: `{provider: "BACHS"}` (#0093). Provider name does not say Paystack.

## KYC (read)

### GET /kyc/draft
Auth: yes. Response `data` (#0094): `{draft: null, currentStep: 0, isDraft: false, kycStatus: "PENDING", submittedAt: null, reviewedAt: null, rejectionReason: null, rejectionNotes: null}`. 200 even with no KYC. The `draft` object shape is unproven.

### GET /kyc/tier-2
Auth: yes. Response `data` (#0095): `{tier: "NONE", tierActivatedAt: null, tierLimits: {LEVEL_1: {currency: "NGN", transactionsEnabled: true, monthlyDeposit: 2000000, weeklyPayout: 350000, monthlyPayout: 1400000}, LEVEL_2: {currency: "NGN", transactionsEnabled: true, monthlyDeposit: 6000000, weeklyPayout: 1400000, monthlyPayout: 5600000}, LEVEL_3: {currency: "NGN", transactionsEnabled: true, unlimited: true}}, canStart: false, canRetry: false, submission: null}`. The limits table is useful for the app. `canStart: false` for a user with tier NONE.

### GET /kyc/tier-3
Auth: yes. Response `data` (#0096): `{tier: "NONE", legacyLevel3: false, canStart: false, canRetry: false, application: null}`.

### GET /kyc/cac/lookup
Auth: yes. Query (#0097), both required: `rc_number` (string), `company_type` (`BUSINESS_NAME` | `COMPANY` | `INCORPORATED_TRUSTEES` | `LIMITED_PARTNERSHIP` | `LIMITED_LIABILITY_PARTNERSHIP`). Query names here are snake_case. No real number was sent, so the success response is unproven.

## User

### GET /user/china-payout-sender
Auth: yes. Response `data` (#0099): `{firstName, lastName, birthDate, nationality, idType, idNumber, city, state, streetAddress, postcode, countryCode}`, all `null` for the persona. Types of the values are unproven.

### PUT /user/china-payout-sender
Auth: yes. An empty body `{}` returned **200** `Sender details saved.` and created a row with all fields null, plus `id`, `userId`, `createdAt`, `updatedAt` (#0144). So no field is required by the server. Field names match the GET above. Allowed values and formats for `nationality`, `idType`, `birthDate`, `countryCode` are unproven. Probing of this endpoint was stopped after this call.

### GET /user/search
Auth: yes. Query: `q` (required). Without it: 400 `{"success":false,"message":"q is required"}` (no `errors` array) (#0100). `q=adaimports` returned `data: []` (#0101), and `q=a` also `[]` (#0103). The persona's own username did not match, so either self is excluded or search needs an exact or longer match (unproven). Item shape unproven.

### PATCH /user/profile
Auth: yes. Empty body: 400 `{field: "", message: "No fields provided"}` (#0150). Fields and rules seen with invalid values (#0151):

| Field | Rule |
|---|---|
| `username` | at least 3 characters, only lowercase letters, numbers and underscores |
| `firstName` | at least 1 character |
| `lastName` | at least 1 character |
| `phoneNumber` | must be a valid phone number (`Please enter a valid phone number`) |
| `middleName`, `dateOfBirth`, `businessName`, `country` | sent as empty or `zzz`, no error shown (unproven: may be accepted, ignored, or checked later) |

Success response unproven.

### PATCH /user/transaction-pin
Auth: yes. Required (#0140, #0141): `currentPin`, `newPin`. Both must be exactly 6 digits (`PIN must be exactly 6 digits`). Success response unproven.

### PATCH /user/security/two-factor
Auth: yes. Required (#0142, #0143): `enabled` (boolean, a string gives `expected boolean, received string`), `password` (string, at least 1 character). The app must ask for the password to flip 2FA. Success response unproven.

## Auth

### PATCH /auth/password
Auth: yes. Required (#0137 to #0139): `currentPassword` (at least 1 character), `newPassword` (at least 8 characters). A new password of `zzzzzzzz` raised no complexity error (#0139), but the check on `currentPassword` failed first, so complexity rules are unproven. Success response unproven.

### POST /auth/password-reset/verify
Auth: no (called without a token). Required (#0146, #0148): `email` (valid email), `code` (exactly 6 digits, `Code must be exactly 6 digits`). Success response, including the shape of `resetToken`, is unproven.

### POST /auth/password-reset/complete
Auth: no. Required (#0147, #0149): `resetToken` (at least 1 character), `newPassword` (at least 8), `confirmPassword` (at least 8, must equal `newPassword`, error `Passwords do not match`). The confirmation is checked on the server, so the app can send both. Success response unproven.

## Uploads

### POST /uploads/signature
Auth: yes. An empty body `{}` returned **200** (#0145). So no body field is required. Response `data`: `{uploadUrl: "https://api.cloudinary.com/v1_1/dq21ruudg/auto/upload", fields: {api_key, folder: "zolan/kyc", timestamp: "1794814197", signature}}`. This is a signed upload to Cloudinary: the app posts the file to `uploadUrl` as multipart form data with these `fields`. The folder was `zolan/kyc` with no input, so whether a body can choose another folder is unproven. Probing was stopped after this call. `api_key` and `signature` are redacted in our log.  The `timestamp` is a Unix time in seconds (1794814197 is 2026-11-16).

## Locations

### GET /locations/countries/{iso}/states
Auth: yes. Example `/locations/countries/NG/states` (#0102). Response `data`: `{country: {iso_code: "NG", name: "Nigeria"}, states: [{code: "AB", name: "Abia"}]}`. 37 states for Nigeria (36 plus the FCT, which is listed as `FC`, "Abuja Federal Capital Territory").

## Risk

### GET /risk-operations
Auth: yes. Response `data`: `[]` (#0098). Item shape unproven.

## Surprises

- **5xx on bad input.** `GET /account/transactions` returns 500 for `type=zzz`, `status=zzz`, `type=TRANSFER`, `type=DEPOSIT` (#0054, #0055, #0059, #0061). The server does not validate these. The app must only send known values.
- **Always 500:** `GET /transfer/fx-quote` (#0076, #0081 to #0085) and `GET /kora/banks` (#0090).
- **Two probes returned 2xx.** `PUT /user/china-payout-sender` with `{}` returned 200 and saved an all-null record (#0144). `POST /uploads/signature` with `{}` returned 200 and issued a signature (#0145). Neither moved money.
- **Rate mismatch.** `/conversions/estimate` gave `0.00449741` (#0072) but `/conversions/quote` and `/conversions/rate` gave `0.00465441` (#0073, #0066) for the same NGN to CNY pair, within minutes. The estimate is about 3.4 percent worse. The app should show the quote, not the estimate, as the final number.
- **Only NGN and CNY convert.** USD pairs return 400 `Unsupported currency pair.` even though USD is a valid enum value everywhere else (#0064, #0065, #0068, #0069).
- **Unknown enum values.** `payeeType` for `/transfer/recipients` and the body of `/transfer/quote` could not be discovered. The validator hides union options behind `Invalid input`.
- **Mixed naming.** Most endpoints use camelCase (`totalBalance`, `quoteId`, `fromAccountId`). Transfer reference data uses snake_case (`country_iso_code`, `from_currency`, `items_per_page`, `iso_code`). CAC lookup uses snake_case query names (`rc_number`, `company_type`). Resolve bank uses `currency: "NG"` while other endpoints use `NGN`.
- **Mixed pagination.** `/china-payments` uses `{items, page, pageSize, total, totalPages}`. `/transfer/institutions` uses `{items, items_per_page, page, total_items, total_pages}`. `/account/transactions` uses `{transactions, nextCursor}`. Other lists (`/conversions`, `/transfer`, `/transfer/recipients`, `/china-payments/beneficiaries`, banks, `/risk-operations`) are plain arrays with no paging.
- **Mixed error style.** Most validation errors have an `errors` array. `/transfer/institutions` and `/user/search` return only `message` (`country_iso_code is required`, `q is required`), with no `errors`. Union failures give `field: ""` or `field: "payeeType"` with just `Invalid input`.
- **PIN length disagrees.** `/user/transaction-pin` requires exactly 6 digits, but `/transfer` only checks at least 4 characters (#0141 versus #0120).
- **Status naming.** The user object says `kycStatus: "NOT_SUBMITTED"` (earlier call) but `/kyc/draft` says `kycStatus: "PENDING"` for the same user with nothing submitted (#0094).
- **Slow endpoints (over 1500 ms):** `/transfer/supported-currencies` 2482 ms (#0033), `/transfer/rates` 2002 ms (#0031), `/china-payments/banks` 1983 ms (#0087), `/conversions/quote` 1677 ms (#0073), `/transfer/institutions` 1621 ms (#0080), `/china-payments/rate` 1530 ms (#0089). Near the line: `/conversions/estimate` 1418 ms (#0072), `/conversions/rate` 1252 to 1354 ms (#0066, #0067). Most other calls take 600 to 650 ms.
- **Stale rates.** Many `/transfer/rates` entries carry a timestamp of `2026-10-06`, about six weeks old (#0031).
- **Odd names.** `GET /paystack/virtual-account/provider` returns `BACHS`, not a Paystack provider (#0093). `China banks` has duplicate bank names under different codes (#0087). `supported-countries` has `currency_code: null` for some countries (#0034).
- **No HTML errors and no 404s** were seen apart from the legitimate 404 on a virtual account that was never requested (#0092).
- **No 401.** The access token did not expire during the sweep.
