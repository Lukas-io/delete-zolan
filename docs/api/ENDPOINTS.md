# Zolan API endpoint reference

Built from real calls to the staging server on 2026-11-16. The Swagger docs show every response as an empty `data: {}`, so this file records what actually came back. Call numbers like `#0052` refer to entries in `docs/api/log/calls.jsonl` (field `n`) and `docs/api/log/2026-11-16.md`.

Test persona: registered, email verified, onboarded, transaction PIN set. No KYC, no accounts, no money. After the second walk she also has a middle name (Ngozi), a changed transaction PIN and password, fictional China payout sender details (ID type PASSPORT, fake number `TEST000001`) and one ALIPAY beneficiary (Wei Zhang). Every list below was therefore empty or near empty, so item shapes for user data (transactions, conversions, transfers, recipients, beneficiaries) are unproven unless stated.

Base path: `/api/v1`. Auth: `Authorization: Bearer <access token>`. Calls #0042 to #0154 were the read sweep. Calls #0160 to #0248 were the second walk (state changing flows on the same persona, still without KYC).

Other error shapes seen in the second walk: `403 {success:false, message, code: "KYC_TIER_REQUIRED"}` (the `code` field exists on at least this one refusal), and `401 {success:false, message:"Token has been revoked"}` for an access token that a logout killed. An expired access token is `401 "Invalid or expired token"` (#0160).

Envelopes:

- Success: `{success: true, message, data}`
- Error: `{success: false, message, errors: [{field, message}]}`. The `errors` array exists only for validation (400). A 500 has only `{success:false, message:"Internal server error"}`.
- Validation errors name the field and the rule, for example `Invalid option: expected one of "NGN"|"USD"|"CNY"`, `Too small: expected string to have >=1 characters`, `Invalid UUID`.
- Money values come back as strings with 8 decimals (`"0.00000000"`). Rates in `/conversions/rate` and `/china-payments/rate` come back as JSON numbers.

Supported currencies for account and conversion endpoints: `NGN`, `USD`, `CNY` (proven by #0042, #0063).

## Refusals without KYC

What a user with tier NONE is told. All walked in the second walk.

| Action | Status | Message | Call |
|---|---|---|---|
| `POST /account/provision` `{}` | 400 | validation: `currency` required (string) | #0164 |
| `POST /account/provision` `{currency:"NGN"}` | 403 | `KYC verification required to provision accounts` | #0167 |
| `POST /account/provision` `{currency:"USD"}` | 403 | same message | #0169 |
| `POST /account/activate` `{}` | 403 | `KYC verification required to activate accounts` (no body field was asked for) | #0165 |
| `POST /paystack/virtual-account` `{}` | 400 | validation: `consent` must be `true` (`Invalid input: expected true`) | #0166 |
| `POST /paystack/virtual-account` `{consent:true}` | 403 | `Complete Tier 1 verification before requesting a virtual account.` with `code: "KYC_TIER_REQUIRED"` | #0168 |
| `POST /china-payments/quote` with a made up `sourceAccountId` | 404 | `Source account not found` (she has no wallet, so a real quote could not be tried) | #0233 |
| `POST /kyc/tier-2/submit` `{}` | 404 | `Tier 2 verification not found.` | #0177 |

So the app can show "verify your identity" on a 403 whose message mentions KYC or Tier 1, and `code: "KYC_TIER_REQUIRED"` is the one machine readable marker (only seen on the virtual account refusal). Starting verification is itself blocked on identity numbers, see the KYC write section.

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
Auth: yes. Response `data`: plain array, empty at first (#0088). Item shape (#0223, #0231): `{id: "cmwiz4z52...", recipientType: "ALIPAY", firstName: "Wei", lastName: "Zhang", recipientRelationship: "SELF", recipientIdNumber: null, accountIdType: "EMAIL" (null if not sent), accountIdentifier: "supplier.wei@example.com", accountIdentifierLast4: ".com", bankCode, bankName, bankBranch, provinceCity (all null for ALIPAY), qrUrl, qrPublicId, qrOriginalFilename, qrMimeType, qrBytes (all null), createdAt, updatedAt}`. The full identifier is returned, plus a `accountIdentifierLast4` helper for masked display. Newest first order is unproven (one item only).

### PATCH /china-payments/beneficiaries/{id}
Auth: yes. This is a full replace, not a partial edit: `{lastName:"Zhang-Li"}` alone gave 400 with `recipientType` and `firstName` required (#0224). Sending the full create body with the new last name gave 200 `{message: "China beneficiary updated", data: {id, recipientType}}` (#0225), and the list showed the change and a new `updatedAt` (#0226).

### DELETE /china-payments/beneficiaries/{id}
Auth: yes. 200 `{message: "China beneficiary deleted", data: {ok: true}}` (#0227). The list was empty afterwards (#0228).

### GET /china-payments/rate
Auth: yes. No params needed. Response `data`: `{ngnPerCnyRate: 214.85000247077502}` (#0089). Number with many decimals. 1530 ms.

### POST /china-payments/quote
Auth: yes. Required (#0122, #0125, #0232): `sourceAccountId` (string, at least 1 character), `recipientAmountCny` (number, greater than 0). Nothing else is asked for, so the quote does not take a beneficiary id. With `{sourceAccountId: "no-account", recipientAmountCny: 500}` the answer was 404 `Source account not found` (#0233). The persona has no wallet and cannot get one without KYC, so the success response is unproven.

### POST /china-payments/beneficiaries
Auth: yes. Required for every type: `recipientType` (`ALIPAY` | `WECHATPAY` | `BANK_ACCOUNT`), `firstName`, `lastName` (each at least 1 character) (#0123, #0126 to #0131).

Extra fields by type:

| recipientType | Extra required fields | Calls |
|---|---|---|
| `ALIPAY` | `accountIdentifier` | #0130 |
| `WECHATPAY` | `accountIdentifier` | #0131 |
| `BANK_ACCOUNT` | `bankCode`, `bankName`, `bankBranch`, `provinceCity`, `accountIdentifier` | #0129 |

Messages for these look like `bankCode is required` (plain text, not the Zod style).

Optional fields (ALIPAY walked, #0222, #0229, #0230):

| Field | Rule |
|---|---|
| `accountIdType` | `EMAIL` accepted (execute lists `MOBILE`, `EMAIL`, `USERNAME`, `QR`). Left out, it is stored as `null`. |
| `recipientRelationship` | one of `SELF` \| `SPOUSE` \| `PARENTS` \| `SONS_AND_DAUGHTERS`. Left out, it is stored as `SELF`. Other value: 400 `Invalid option: expected one of "SELF"|"SPOUSE"|"PARENTS"|"SONS_AND_DAUGHTERS"` |

Success: **201** `{message: "China beneficiary created", data: {id: "cmwiz4z52...", recipientType: "ALIPAY"}}`. Only the id and type come back, so the app has to re-read the list for the rest. ALIPAY needed just `recipientType`, `firstName`, `lastName`, `accountIdentifier` (#0222). Other types are as in the table above, not created.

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

## KYC (write, probed with empty bodies only)

No identity number was sent. Nothing was submitted.

### POST /kyc/phone/otp
Auth: yes. Required: `phone` (string) (#0170). With `phone: "+2348000000117"` (the persona's toll-free number) it answered 200 `{success:true, message:"Success", data:{success:true}}` (#0171). A text was presumably sent to nobody. The verify side of this was not walked (the endpoint name for it is unknown, unproven).

### POST /kyc/tier-1/sessions
Auth: yes. Empty body gives 400 with two required fields (#0173): `nin` (string, a national identity number) and `consentGranted` (must be `true`). Not walked further because it needs a real NIN, which we do not send. So the provider name, any URL or token to open on the phone, and the session reference are unproven. `GET /kyc/tier-1` before and after the probe was unchanged: `{tier:"NONE", tierActivatedAt:null, verification:null, canStart:true, canRetry:false}` (#0172). `POST /kyc/tier-1/sessions/{ref}/completed` was therefore not called (there is no reference).

### POST /kyc/draft
Auth: yes. Required (#0174): `data` (an object, "record") and `currentStep` (number). The shape inside `data` is unproven. The matching read is `GET /kyc/draft`.

### POST /kyc/submit
Auth: yes. This looks like the business details form (the name suggests tier 1 business verification, unproven). An empty body lists every required field (#0175, full text in the log):

| Field | Rule |
|---|---|
| `businessName`, `tradingName`, `businessEmail`, `businessDescription`, `rcNumber`, `tinNumber` | string |
| `tradingNameSameAsRegistered`, `phoneVerified`, `pepDeclaration`, `termsDeclaration` | boolean |
| `businessType` | `PRIVATE_LIMITED_COMPANY` \| `PUBLIC_LIMITED_COMPANY` \| `SOLE_PROPRIETORSHIP` \| `PARTNERSHIP` \| `NGO_NON_PROFIT` \| `OTHER` |
| `industry` | `IMPORT_EXPORT` \| `MANUFACTURING` \| `AGRICULTURE` \| `TECHNOLOGY` \| `LOGISTICS` \| `TRADING` \| `PROFESSIONAL_SERVICES` \| `FINANCIAL_SERVICES` \| `CONSTRUCTION` \| `EDUCATION` \| `HEALTHCARE` \| `MEDIA` \| `RETAIL` \| `ENERGY` \| `OTHER` |
| `monthlyVolume` | `UNDER_10000` \| `BETWEEN_10000_AND_50000` \| `BETWEEN_50000_AND_200000` \| `BETWEEN_200000_AND_1000000` \| `OVER_1000000` |
| `sourceOfFunds` | `BUSINESS_REVENUE` \| `EXPORT_PROCEEDS` \| `IMPORT_TRADE` \| `INVESTMENT_FUNDING` \| `FREELANCE_CONSULTING` \| `OTHER` |
| `phoneCountryCode`, `phoneNumber` | string |
| `streetAddress`, `city`, `state`, `postalCode`, `country` | string |
| `utilityBillUrl`, `cacCertificateUrl`, `memartUrl` | string (uploaded file URLs) |
| `representatives` | array (item shape unproven) |

### PUT /kyc/tier-2/draft
Auth: yes. Empty body: 400 `{field:"", message:"Provide an address or proof-of-address update."}` (#0176). So the body is an address or a proof-of-address document, at least one of them. Field names are unproven.

### POST /kyc/tier-2/submit
Auth: yes. Empty body: 404 `Tier 2 verification not found.` (#0177). There must be a tier 2 draft first. The persona cannot start tier 2 (`canStart: false`).

## User

### GET /user/me
Auth: yes. Response `data.user` (#0183): `{id, email, firstName, middleName, lastName, dateOfBirth (null), phoneNumber, businessName, username, emailAlias, emailTwoFactorEnabled (bool), lastAppLoginAt (ISO time, moves with each login), country ("NG"), hasOnboarded (bool), kycStatus ("NOT_SUBMITTED"), kycTier ("NONE"), tierActivatedAt (null), createdAt, kyc (null), roles (["USER"])}`. Note the wrapper: the user is under `data.user`.

### GET /user/china-payout-sender
Auth: yes. Before any save, `data` had all fields `null` (#0099). After a save (#0219) `data` is: `{id: "cmwiy15dg...", userId, firstName: "Adaeze", lastName: "Okonkwo", birthDate: "1990-04-12", nationality: "NG", idType: "PASSPORT", idNumber: "TEST000001", city: "Lagos", state: "Lagos", streetAddress: "14 Admiralty Way", postcode: "101233", countryCode: "NG", createdAt, updatedAt}`. All values are strings.

### PUT /user/china-payout-sender
Auth: yes. Saves the sender record. One record per user, and it is a partial update: fields you leave out keep their old value (#0220 changed only four fields and the rest stayed).

- An empty body `{}` returned 200 `Sender details saved.` (#0144). No field is required.
- `idType` is the only field the server checks. Allowed values: `ID_CARD` and `PASSPORT`. Anything else is 400 `Invalid option: expected one of "ID_CARD"|"PASSPORT"` (#0217).
- Every other field is accepted as any text. #0220 saved `birthDate: "12/04/1990"`, `nationality: "Nigeria"`, `countryCode: "NGA"` and an empty `postcode` with 200. The app must therefore do its own checks (the shapes that matched the rest of the API are `YYYY-MM-DD`, two letter country codes).
- A full save returned 200 `Sender details saved.` and `data` is the whole record, same shape as the GET (#0218, #0221).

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
| `middleName` | accepted. `{middleName:"Ngozi"}` gave 200 and `GET /user/me` then showed it (#0182, #0183) |

Success: 200 `{message: "Profile updated.", data: null}`. Re-read `GET /user/me` afterwards.

Which fields can be edited (second walk):

| Field | Result | Calls |
|---|---|---|
| `middleName`, `firstName`, `lastName`, `username` | editable, 200 | #0182, #0190 |
| `phoneNumber` | editable if valid (rule above) | #0151 |
| `dateOfBirth` | silently ignored. A body holding only this field is 400 `No fields provided`, and `/user/me` still showed `dateOfBirth: null` | #0184, #0185, #0189 |
| `businessName`, `country`, `email` | silently ignored the same way (400 `No fields provided`). Not editable here. | #0186, #0187, #0188 |

So unknown or protected fields are dropped without a message. When a body contains only those, the answer is `No fields provided`. The `username` rule message is `Username may only contain lowercase letters, numbers, and underscores` (#0191).

### PATCH /user/transaction-pin
Auth: yes. Required (#0140, #0141): `currentPin`, `newPin`. Both must be exactly 6 digits (`PIN must be exactly 6 digits`).

- Success: 200 `{message: "Transaction PIN updated.", data: null}` (#0193).
- Wrong current PIN: **409** `{success:false, message:"Current PIN is incorrect."}` (#0192). Note 409, not 401 or 400.
- New PIN equal to the current one: 400 validation, field `newPin`, `New PIN must be different from current PIN` (#0194). This check runs before the current PIN check.
- `GET /user/transaction-pin/status` stays `{isSet: true}` (#0195).

### PATCH /user/security/two-factor
Auth: yes. Required (#0142, #0143): `enabled` (boolean, a string gives `expected boolean, received string`), `password` (string, at least 1 character). The app must ask for the password to flip 2FA.

- Success: 200 `{message: "Sign-in verification settings updated.", data: {enabled: false}}` (#0200). `GET /user/me` then shows `emailTwoFactorEnabled: false` (#0201). Turning it back on gave `data: {enabled: true}` (#0204, #0205).
- Wrong password: **401** `Password is incorrect.` (#0203).
- With it off, `POST /auth/verify` returns tokens directly (see Auth).

## Auth

### POST /auth/verify (login)
No auth. Body `{email, password}`.

- Two-factor on (the default): 200 `{message: "Verification code sent.", data: {requiresTwoFactor: true, challengeId, resendAvailableIn: 60}}` and a 6 digit code is emailed, valid 10 minutes (#0178).
- Two-factor off: 200 `{message: "Credentials verified.", data: {requiresTwoFactor: false, verified: true, user: {id, email, businessName}, accessToken, refreshToken}}`. Tokens come straight back, no code (#0202).

### POST /auth/verify-otp
No auth. Body `{email, challengeId, code}`. Success 200 `{message: "Verification code confirmed.", data: {verified: true, user: {id, email, businessName}, accessToken, refreshToken}}` (#0181).

- Wrong code: **400** `{success:false, message:"Invalid code. Please try again."}` (#0180). No remaining attempts count and no `errors` array.
- One wrong code did not burn the challenge: the right code worked right after (#0181).
- After a proper resend, the OLD code is dead. It gave the same 400 `Invalid code. Please try again.` and only the new code worked (#0214, #0215). The app must tell the user to use the newest email.

### POST /auth/resend-otp
No auth. Body `{email, challengeId}`.

- Too early (a few seconds after the code was sent): **429** `{success:false, message:"Please wait 60s before requesting another code."}` (#0179). The wait is in the message text only, there is no `retryAfter` field and no `Retry-After` header was recorded. Drive the countdown from `resendAvailableIn` in the login or register response.
- After the wait: 200 `{message: "Verification code resent.", data: {challengeId, resendAvailableIn: 60}}`. The `challengeId` stays the same (#0213). The new email arrived within about a minute.

### POST /auth/refresh
No auth. Body `{refreshToken}`. Success 200 `{message: "Token refreshed.", data: {accessToken, refreshToken}}`, and the refresh token is replaced each time (#0163, #0199). A refresh token that was already used or revoked gives **401** `Token reuse detected. All sessions have been revoked.` (#0210, #0240, #0245). That message really revokes everything for the user (see Sessions below).

### PATCH /auth/password
Auth: yes. Required (#0137 to #0139): `currentPassword` (at least 1 character), `newPassword` (at least 8 characters).

- Success: 200 `{message: "Password changed.", data: null}` (#0196).
- Wrong current password: **401** `Current password is incorrect.` (#0197). The same 401 status is used for a bad access token, so the app must read the message to tell them apart.
- Complexity rules for `newPassword` are unproven (a generated mixed password was accepted).
- Sessions survive: right after the change the old access token still worked (`GET /user/me` 200, #0198) and `POST /auth/refresh` with the old refresh token still worked (#0199). The server does not sign other devices out when the password changes.

### POST /auth/password-reset/request
No auth. Body `{email}`. 200 `{message: "If an account exists with this email, a reset code has been sent.", data: null}` (#0206). The wording is the same whether or not the account exists. The email titled "Reset your Zolan password" carries a 6 digit code, valid 15 minutes, single use.

### POST /auth/password-reset/verify
No auth. Required (#0146, #0148): `email` (valid email), `code` (exactly 6 digits, `Code must be exactly 6 digits`). Success: 200 `{message: "Code verified.", data: {resetToken: "<opaque string>"}}` (#0207). Took 1.9 s.

### POST /auth/password-reset/complete
No auth. Required (#0147, #0149): `resetToken` (at least 1 character), `newPassword` (at least 8), `confirmPassword` (at least 8, must equal `newPassword`, error `Passwords do not match`). The confirmation is checked on the server, so the app can send both.

Success: 200 `{message: "Password reset successfully. Please sign in.", data: null}` (#0208). The message says to sign in again, but the old access token kept working (`GET /user/me` 200, #0209, #0211). The old refresh token did not: refresh gave 401 `Token reuse detected. All sessions have been revoked.` (#0210). So a reset kills refresh tokens but not the access token already issued, which then runs out in at most 15 minutes. Login with the new password works with a fresh code (#0212 to #0215). The reset token's reuse was not tried.

### POST /auth/logout
Auth: yes. Body: none needed. `{}` was accepted, 200 `{message: "Signed out.", data: null}` (#0234).

- What it kills: the access token that made the call. Next call with it is 401 `Token has been revoked` (#0235, #0239).
- With an empty body the refresh token is NOT revoked: `POST /auth/refresh` still worked and gave a fresh pair (#0236, #0237).
- With `{refreshToken}` in the body (#0238) both the access token and that refresh token are dead. Using the refresh token afterwards gave 401 `Token reuse detected. All sessions have been revoked.` (#0240).
- So the app must send the refresh token in the logout body.

### POST /auth/logout-all
Auth: yes. `{}` accepted. 200 `{message: "All sessions signed out.", data: null}` (#0243). Afterwards the access token is 401 `Token has been revoked` (#0244) and the refresh token is 401 `Token reuse detected. All sessions have been revoked.` (#0245). A new login with a code works (#0246, #0247).

### Sessions: what really happens
| Event | Old access token | Old refresh token |
|---|---|---|
| Password change | still works | still works |
| Password reset | still works until it expires | refused (`Token reuse detected...`) |
| Logout, empty body | refused (`Token has been revoked`) | still works |
| Logout with refresh token | refused | refused |
| Logout all | refused | refused |

Refusing a refresh token with `Token reuse detected. All sessions have been revoked.` happens for any refresh token the server no longer holds. After seeing it the app must clear stored tokens and send the user to login.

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
- **Logout with an empty body leaves the refresh token alive** (#0234, #0236). Only a logout that sends `refreshToken` ends the session fully (#0238).
- **Reusing a dead refresh token says "Token reuse detected. All sessions have been revoked."** even when it is just a token that logout or a reset already killed (#0210, #0240, #0245).
- **Password change signs nobody out**, and a password reset leaves the issued access token alive (#0198, #0209).
- **Wrong credentials use three different statuses:** wrong login code 400 (#0180), wrong password 401 (#0197, #0203), wrong PIN 409 (#0192). Too early resend is 429 (#0179).
- **The sender endpoint checks almost nothing.** `PUT /user/china-payout-sender` stores any text for dates, country and nationality (#0220). Only `idType` (`ID_CARD`, `PASSPORT`) is checked.
- **Profile fields are dropped silently.** `dateOfBirth`, `businessName`, `country` and `email` are ignored by `PATCH /user/profile`, with the confusing answer `No fields provided` when nothing else was sent (#0184 to #0188).
- **Beneficiary edit is a full replace** (PATCH needs `recipientType` and `firstName` again, #0224).
- **A phone OTP was accepted for the toll-free number** (#0171). The API does not tell whether a text was really sent.
- **Tier 1 verification asks for a NIN up front** (`nin`, `consentGranted: true`, #0173). The persona flow cannot go further without a real national identity number, so the provider and session reference are still unknown.
- **Slow endpoints (over 1500 ms):** `/transfer/supported-currencies` 2482 ms (#0033), `/transfer/rates` 2002 ms (#0031), `/china-payments/banks` 1983 ms (#0087), `/conversions/quote` 1677 ms (#0073), `/transfer/institutions` 1621 ms (#0080), `/china-payments/rate` 1530 ms (#0089). Near the line: `/conversions/estimate` 1418 ms (#0072), `/conversions/rate` 1252 to 1354 ms (#0066, #0067). Most other calls take 600 to 650 ms.
- **Stale rates.** Many `/transfer/rates` entries carry a timestamp of `2026-10-06`, about six weeks old (#0031).
- **Odd names.** `GET /paystack/virtual-account/provider` returns `BACHS`, not a Paystack provider (#0093). `China banks` has duplicate bank names under different codes (#0087). `supported-countries` has `currency_code: null` for some countries (#0034).
- **No HTML errors and no 404s** were seen apart from the legitimate 404 on a virtual account that was never requested (#0092).
- **No 401.** The access token did not expire during the sweep.
