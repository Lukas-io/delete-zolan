# Needed designs

States and screens the app needs that the Figma file does not draw. They are not built from guesses: where a state is unavoidable the app uses a stand in and says so in the last column. This list is written for the designer. The matching list for the backend developer is [../api/GAPS.md](../api/GAPS.md).

How to read it: ids (`N1`, `N2`, ...) are stable and never reused, because code comments cite them (`TODO(design): N26`). Find every code reference with `grep -rn "TODO(design)" lib`. Ids are not consecutive. "Area" is the screen or flow; "Where in the app" names the code file a comment points at, or says "no code reference" when the row is documentation only. Rows marked "merged with" absorbed a duplicate. Resolved rows are at the end of each part. Add a row whenever a build step finds a missing state; do not invent the screen.

Send pass (2026-12-08, Figma section Send 3833:112604): the Send tab is the recipient list (All, flag chips, More sheet with Remove), Send to new recipient opens the Payment type sheet (Bank Account, Alipay, WeChat), then the currency list for Bank Account. China, Alipay and WeChat run on to amount, review, PIN, success and failure as drawn. US, Euro, South Africa, Mobile money, Ghana, India, Hong Kong and Stablecoin are drawn only down to the recipient form and its sheets, so N7 stays open (the app continues them through the same amount, review and PIN steps). N34, N37 and N38 are unchanged by the new frames. N39 is resolved for entry (the Payment type sheet plus the currency list picks the corridor); Mobile money and Ghana still have no own landing frame, they follow the picked currency.

## 1. Personal

### Sign in, sign up and onboarding

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N1 | Login | Emailed sign in code screen after the password | login_controller, mock_account_store, mock_session_repository | The backend always emails a code on login (GAPS F3). |
| N2 | Login, sign up, forgot password | Error states: wrong password, wrong or expired code, email already used, too many attempts | forgot_controller, signup_otp_flow | Only unlabeled row variants exist. |
| N12 | Copy | Personal screens carry Business sign up copy; sheets are titled "Wallet"; typos ("suucessful", "recipent", "Honk Kong", "Who are you send to?"); GBP success says NGN; password success says "Your transaction PIN is ready.". The Business sign up frames show the Personal subtitle "Create your account to save your business profile and manage cross-border payments." on every step, kept neutral (merged with N133) | auth_forgot_copy, auth_onboarding_copy, auth_signup_copy, zl_palette | Copy defects across the file. |
| N14 | Onboarding, sign up | Where the user accepts Terms and Privacy Policy (the old line under the buttons was removed, nothing replaces it) | onboarding_screen | Legal consent is not drawn. |
| N15 | Login, passcode | Where the top right support chat icon opens when the user is signed out | login_pin_screen, login_screen | Support is behind sign in. |
| N16 | Onboarding | Whether Switch to Zolan Business opens a Business carousel before the picker, and what Apple and Google sign in do | no code reference | Business carousel is not inventoried, social sign in has no endpoint. |
| N17 | Sign up | Button label on the Account created sheet, and loading and error states for the PIN steps | no code reference | Button text is hidden in the export. |
| N74 | Auth | Create password draws rule chips, while the brief says the list was removed | no code reference | Chips built as drawn, rules served by the mock. |
| N200 | Login | The authenticator code screen is drawn only inside two-factor setup. At login it is reused as is (title, six boxes, Continue); no way out when the authenticator is lost (use a backup code, contact support). Two factor backup codes are also not drawn (PRD) | no code reference | Login challenge reuses the setup screen. |
| N250 | Auth | Forgot PIN flow (reset the transaction PIN when it is forgotten) | no code reference | PRD point, not drawn. Not built. |

### Home, rewards and notifications

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N8 | Notifications | List with real rows for For you and General. The tabs and the "No notification" empty state are drawn and built (resolved 2026-12-08); the rows are still not drawn | no code reference | Frame has tabs and the empty state only. |
| N10 | Home | Loading and error states for balances and transactions | home_screen, transactions_screen | Not drawn. |
| N19 | Home | KYC card in review and failed states | home_kyc_card | Only the not started card is drawn. |
| N20 | Home | Icon for the Rewards chip | no code reference | A coins glyph stands in. |
| N21 | Home | What a tap on a promo banner does. Autoplay is built (2026-12-08, interval served by the mock config, paused while touched, off with reduced motion) | no code reference | Banner variants are drawn, the tap is not. |
| N59 | Push | What a tapped notification opens for each kind (transaction, KYC, security) and how a notification looks while the app is open (a toast stands in) | no code reference | Only the Enable notifications step is drawn. |
| N100 | Home | What triggers the "The first deposit is free" sheet (built: once per session on Home for a verified user with no deposit) and the button typo "Fund ny wallet" (built as "Fund my wallet") | no code reference | Trigger not drawn. |
| N55 | Referral | Avatar images, reward currency, loading and error states | referral_screen | Hero uses icon avatars, rows show the reward in the stored currency. |

### KYC

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N3 | KYC | Submitted, in review, approved and rejected screens after the questionnaire | kyc_screen | The flow ends at the PEP page. |
| N52 | KYC | Real option list for the Nationality sheet (the frame lists business types) and for the Source of funds sheet (last row is a leftover) | no code reference | Placeholder rows. |
| N53 | KYC | What Other (please specify) opens, loading and error states, leave confirmation | mock_kyc_forms | Not drawn. |
| N70 | KYC | Number pages for the Passport and Driver License choices (only the NIN page is drawn) | mock_kyc_forms | Stand in pages built from the NIN page. |
| N71 | KYC | Options of the Proof of address type sheet (only Utility bill is named) | mock_kyc_forms | Stand in options. |
| N72 | KYC | The second label on ID Verification reads Country above Select document type | mock_kyc_forms | Built as Document type. |
| N80 | KYC | Account verification cards for Not verified, Rejected (with a reason) and Locked levels | kyc_level_view | Only Verified and Under review are drawn. |

### Wallets, add money, convert and withdraw

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N5 | Convert | Review step (and PIN, if the policy turns it on) | convert_screen | Payout has both, Convert has neither. |
| N6 | Withdraw | Review step, PIN and a complete success sentence ("You have withdrawn" stops short). Share receipt is drawn and built (2026-12-08) | withdraw_amount_screen | Same as N5. |
| N24 | Add money | Resolved 2026-12-08: "I have paid" is drawn again and built (closes the sheet and refreshes balances). Still needed: loading and error states for the bank account | no code reference | The frame draws "I have paid". |
| N25 | Wallet | Wallets list screen is drawn and built (resolved 2026-12-08). Still needed: address creation loading state. Loading and error states of the Wallets list and what a failed account request shows (merged with N101) | no code reference | Not drawn. |
| N28 | Withdraw | Loading and error states of the saved bank account list | withdraw_screen | Not drawn. |
| N29 | Withdraw | Bank logos | withdraw_screen | A bank icon stands in. |
| N30 | Withdraw | Fee row, and what tapping "To" on the amount screen does. Loading state of the arrival time (merged with N104) | withdraw_amount_screen | Not drawn. |
| N31 | Withdraw | Loading, error and no result states of Select bank | bank_picker_sheet | Not drawn. |
| N32 | Withdraw | Add account validation errors (bad number, name mismatch, already saved) and delete | add_bank_account_screen | Not drawn. |
| N76 | Account | Add bank account: the account name now comes from a lookup through the mock (2026-12-08). Still needed: loading and failure states of the lookup | add_bank_account_screen | Lookup state not drawn. |
| N102 | Wallet | Request account sheet for NGN, EUR and GBP (fees, type) and loading and error states of the terms | no code reference | Only the USD request is drawn. |
| N105 | Convert | Success copy: "suucessful" and "sent to the recipient's bank account" on both Convert and Convert crypto (app keeps its own wording) | no code reference | Copy defect. |
| N160 | Wallet | Wallet detail is drawn without the Cash/Stablecoin tabs and pager dots in every foreground frame (Personal and Business), while the blurred backgrounds behind the account details sheets still show the tabbed version. Built without tabs, one wallet per screen, opened from Home or the Wallets list | no code reference | Two versions in the file, confirm the untabbed one. |
| N220 | Convert | Conversion failed result screen (not debited). No finance reference on Mobbin, so the failure shows inline under the amount | convert_screen | Only the success state is drawn. |
| N253 | Convert | Convert inside Send when the balance is too low for the payment | no code reference | PRD point, not drawn. Not built. |

### Transactions

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N4 | Transactions | Transaction detail fee row and the pending, failed and reversed variants. Recipient, rate, type, status, date, reference and description are drawn (frame 3472:11609) and built | transaction_detail_screen | The drawn detail has no fee and one status look. |
| N26 | Transactions | List loading and error states, no results for a search or filter | transactions_screen | Not drawn. |
| N27 | Transactions | Detail loading and error states | transaction_detail_screen | Not drawn. |
| N103 | Transactions | Type filter drawn with All type, Conversion, Withdrawal, Funding only, so Send transfers cannot be filtered | no code reference | Send types are missing. |
| N162 | Transactions | The filtered result frame shows a CNY chip although the Currency list has no CNY, and red amounts with a plus sign (Funding, pending) | no code reference | Chips and signs do not follow the filter sheet. |
| N221 | Transactions | Paging footer: loading and retry rows when more transactions load at the end of the list. No finance reference on Mobbin, so the list loads in one page | transactions_screen | Not drawn. |

### Send

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N7 | Payout | Amount, review, PIN and result for US, Euro, Africa, India, Hong Kong and Stablecoin corridors. Also N36: the same corridors, listed twice (merged) | no code reference | Those groups stop at the pickers. |
| N34 | Payout | Edit action in the More sheet | no code reference | Only Remove is drawn. |
| N35 | Payout | Flags for India, Hong Kong and euro countries. Also the flags drawn for Andorra, Senegal and the euro countries: no flag assets exist yet (merged with N90) | mock_payment_catalog, recipient_details_screen | A globe icon stands in. |
| N37 | Payout | Empty state copy for No result in the currency picker | payment_currency_screen | The frame reuses the recipient copy. |
| N38 | Payout | Alipay and WeChat end frames | no code reference | They still show the PIN template. |
| N39 | Payout | Corridor entry for Mobile money and Ghana | no code reference | No landing or currency frame. |
| N40 | Payout | Ghana labels two selects "Recipient type" (read as Account type) | mock_payment_catalog | Ambiguous. |
| N41 | Payout | US form draws First name, Last name and Recipient name together | mock_payment_catalog | Unclear which apply. |
| N42 | Payout | US state sheet | mock_payment_catalog | Select has a chevron but no sheet. |
| N43 | Payout | Bank name sheets repeat ACH and Wire transfer; Stablecoin Network sheet has 2 rows. The full corridor, bank, network, country and state lists, fees and limits come from the mock catalog (GAPS S17); the drawn sheets show only a few rows (merged with N62) | mock_crypto_networks, mock_payment_catalog | Full lists unknown. |
| N44 | Payout | Validation error states for recipient fields | recipient_form_controller | Not drawn. |
| N45 | Payout | Mobile money country sheet (Senegal drawn) | mock_payment_catalog | Not drawn. |
| N60 | Send | The Send tab draws a back arrow on its root screen (Who are you sending to?), which has nothing to go back to as a tab; the app hides it | no code reference | Back on a tab root. |
| N61 | Send | Where the Payment type sheet opens: Send to new recipient on the list is assumed (China draws it after the currency list, Alipay and WeChat straight after the list) | no code reference | Overlay frames sit out of order. |
| N91 | Send | Placeholders and labels differ per corridor (Select recipient type, Recipient type, Select bank, Iban) and Euro Account name placeholder reads "Accont name"; the app follows the frames and fixes the typo | no code reference | Copy inconsistencies. |
| N252 | Send | Beneficiary details screen and a Send again action on a past transfer | no code reference | PRD point, not drawn. Not built. |

### Rates

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N11 | Rates | Waitlist input (the copy asks what the user would send, but there is no field) and a fix for the double bottom bar | rate_waitlist_view | Kenya frame. |
| N46 | Rates | List loading and error states | rates_screen | Not drawn. |
| N47 | Rates | No result in the currency sheet | rate_currency_sheet | Not drawn. |
| N48 | Rates | Stale rate indicator | rates_screen | Some rates are weeks old. |
| N49 | Rates | Payout select options in the calculator | rate_calculator_screen | Not drawn. |
| N50 | Rates | Rate loading and error, and a pay currency picker | rate_calculator_screen | Chip drawn with a chevron, no sheet. |
| N150 | Rates | List titles mix codes and countries (USD, United Kingdom, Canada with the UAE flag, NGN, Kenya); the app shows country names with the right flags | no code reference | Inconsistent frame. |

### Account

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N9 | Support, Terms | Real screens or confirmation that both open Intercom or a web page | support_screen | Only notes and a stub frame. |
| N51 | Personal details | Utility bill upload accepting PDF, JPEG and PNG (only images can be picked today) | edit_address_screen | The upload box names three formats. |
| N54 | Account | Terms & Privacy Policy as one row, and where each page opens | legal_sheet | A sheet with two rows stands in. |
| N56 | Account | Bank account list loading and error states | bank_accounts_screen | Not drawn. |
| N57 | Personal details | Next of Kin validation errors and the phone prefix picker | edit_next_of_kin_screen | The frame shows a prefix dropdown only. |
| N58 | Account | Delete account failure states and the final entry point (landing menu and Personal details both draw it) | delete_account_screen | Both are built. |
| N73 | Account | Two-factor authentication once enabled: the Deactivate 2FA screen is drawn (frame 3992:170478, built on the intro screen), the confirmation before turning it off is built from a Mobbin reference (2026-12-08), the wrong-code state is not drawn | no code reference | The code screen shows the mock's message under the boxes and shakes. |
| N75 | Account | Notification channels: charge details and failure state | no code reference | Toggle settles, failure shows a notice and reverts. |
| N140 | Account | What Switch to Zolan Business and Switch to Zolan Individual do (Personal and Business landing rows), and whether they ask for confirmation | account_home_screen | A log out sheet that says what switching does stands in (switching logs you out so you can log in to the other account), the other side is a separate account. |
| N141 | Account | Personal and Business details draw a chevron on Country, but not where it leads (country list or fixed) | business_details_screen, personal_details_screen | Built as a plain row. |
| N142 | Account | Account landing frames end at Log out: Delete account lives only on the details screens; Business Contact details show a Next of Kin row that the Business frames do not explain (Business owner or the business) | no code reference | Next of Kin edits the signed in owner. |
| N202 | Account | Two-factor frame 2fa/3974:164336 draws an older intro with three rows (authenticator, Email address, Enter Verification code, each with a chevron and "Receive OTP via ..." text). The Account frames 3990:170048 and 3992:170478 draw two rows without chevrons. The app follows the Account frames | no code reference | Two versions in the file. |
| N203 | Account | Wording of the notice when a new address sends proof of address back to review, and whether the user is warned before saving | no code reference | Toast "Address saved. Proof of address is back in review." stands in. |
| N204 | Account | Validation messages for postal code, Next of Kin email and phone (inline under the field, like the Forgot password email error) | no code reference | Built with stand-in wording served by the mock. |
| N251 | Account | Change email or phone number (verification screens and success) | no code reference | PRD point, not drawn. Not built. |
| N254 | Account | Verified profile fields shown locked with a link to support to change them | no code reference | PRD point, not drawn. Not built. |

## 2. Business

### Onboarding and KYB

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N63 | Business information | The frame labels the first income select "Expected monthly income" but the sheet is Annual Turnover, and the Industry sheet lists Jewellery twice and shows a stray "Middle Name" search field | no code reference | Label and list mismatches. |
| N64 | Business onboarding | What "Other (please specify)" opens in Company Type and Primary Source of Income; full option lists for Proof of Address and ID Document Type (the sheets are cut off at two rows) | no code reference | Not drawn. |
| N65 | Business onboarding | In review and error states after Submit (the drawn end is the Verification completed sheet) | no code reference | Not drawn. |
| N110 | KYB | Leftover copy in the frames, not shown: the subtitle "Create your account to save your business profile and manage cross-border payments." under every step title, the BVN line "Dial *565*0# on your registered number..." on the upload source frames, and "₦23,000.00" and "Helper Text" in the owners frame. The owners upload box repeats the label "ID Document Type" (shown as "ID Document"). The Industry sheet shows a search field placeholder "Middle Name" (shown as Search) and lists Jewellery twice. | no code reference | Copy defects in the Business information, address, document and owners frames. |
| N111 | KYB | Account verification rows while the steps are still open (Not started, Done), and a rejected state with a reason and a way to fix it. Account verification frame shows Verified on Business information and Under review on the other three cards at once, with no state for a step not yet done (merged with N241). The KYB "more information needed" request is also not drawn (PRD) | no code reference | Only Verified and Under review are drawn, so the hub shows once the business is submitted. |
| N112 | KYB | Validation errors per field (email, ownership under 25% or over 100%, file too large or wrong type) and an upload failure state | no code reference | Not drawn, a toast stands in. |
| N113 | KYB | State and Country lists (the frames show Lagos and Nigeria only) and what the Choose from file source opens on iOS and Android | no code reference | Option lists unknown. |
| N120 | Business gate | "Verify your account / complete our kyc process" (frames 3776:126106 and 3833:135055, greeting Hi, Ebube) is Personal copy. A Business user is sent to KYB; a notice sheet titled "Verify your business" stands in. Also the Business Home KYC leftover card in frame 3776:128207 ("Complete your KYC", no Rewards chip) | zl_verify_entry | Personal leftovers inside the Business frames. |
| N121 | Business Home | KYB card failed state, and the Verification completed moment on Home when KYB turns verified (the sheet is drawn at 3788:49894 in KYB) | no code reference | Only the not started card is drawn. |
| N130 | Onboarding | The Personal and Business segment on the carousel and the account type picker overlap: the picker frames start with nothing selected in both sections, so the segment choice does not preselect it | no code reference | Picker built as drawn, unselected. |
| N131 | Sign up (Business) | The first Business details frame reads "Select industry" under both selects while the filled frames and sheets read "What do you want to do on Zolan?" and "How did you hear about Zolan?"; the app shows "Select". Validation errors for the business name and the two selects are not drawn | no code reference | Placeholder mismatch, no error states. |
| N132 | Onboarding (Business) | The "Get paid in USD, GBP, and EUR" art is vector only in the file, rebuilt in Flutter (cards, flags and amounts are illustrative copy) | no code reference | No exported asset. |

### Home and Send

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N161 | Business Send | The bank transfer success mark is a flat blue badge on Business and a cyan gradient on Personal (built per side); the Business frames also keep the leftover subtitle "Create your account to save your business profile..." under every step title (not shown) | no code reference | Art differs, copy leftover. |
| N255 | Business Home | Role based Business Home (what a member without balance or transfer permission sees) | no code reference | PRD point, not drawn. Not built. |
| N256 | Typos in frames | Corrected in the app, please fix in the file: "Enter the same pin you just created" should read PIN (Confirm your PIN, Personal and Business sign up, Change PIN); "Forgot Password ?" has a stray space before the question mark (Login passcode). Also: Business KYB field "Expected monthly income" opens the "Annual Turnover" sheet with annual ranges (the filled value "$1,000-$5,000" is in neither list), and "Primary source of funds" opens "Primary Source of Income"; the app follows the frames word for word until the labels are settled. Also: the Personal sign up details and password steps (3450:5287, 3540:18286) use the subtitle "Create your account to save your business profile and manage cross-border payments.", which reads as Business copy on the Personal side; the app follows the frame until the designer confirms. | Business KYB profile step, sign up PIN confirm, Account Change PIN, Login passcode | The app uses the corrected spelling for the two typos and the frame text for the KYB labels. |
| N257 | Account type picker | The business card reads "Registered business · Pay and get paid in your company's name." unselected (3988:167506) and "Business Account · Send money directly to your recipient's bank account." selected (3988:167528). Text changing on tap was confusing, so the app keeps "Registered business" in both states, matching the "choose Registered business" hint. Please confirm one label. | lib/view/auth/account_type_screen.dart | App uses Registered business in both states. |

### Team

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N66 | Team | The Block and Remove confirmations (a confirm sheet stands in) | no code reference | Not drawn. |
| N67 | Team | Status value on the member sheet reads "Unblock" for an active member (Active and Blocked stand in), and the blocked look of a list row. Same as the Unblock status wording in N240 (now N69) | team_member_sheet | Frame 3791:77136 and the list are drawn for one state only. |
| N68 | Team | Where Remove team member lives (the row long press More sheet stands in), no result for a search, and loading and error states of the list | team_screen | Remove is not drawn anywhere. |
| N69 | Add team member | Four filled frames keep a leftover progress bar under the back arrow (not built), and the validation errors (email already used, invalid email) are not drawn. Add team member draws a progress bar under the top bar and Edit team member does not; built with no progress bar (merged with N240) | lib/view/business/team/team_member_form_screen.dart | Frames 3932:244471 to 3932:244734. |

## 3. Resolved

| Id | Area | What is missing | Where in the app | What the app does meanwhile |
|---|---|---|---|---|
| N13 | Security | Where the user turns Face ID on. The passcode screen shows Face ID, but no setting or prompt enables it, so the toggle stays hidden (off-design) and only earlier opt-ins work. | no code reference | Resolved: the Face ID switch now lives on Security (frame 3772:61169, see N201); the post sign-in offer (ZlBiometricOffer) remains an undrawn extra. |
| N18 | Home | Resolved 2026-12-08: Withdraw is drawn on the Cash wallet detail (Send, Withdraw, Add, Convert) and built there; Home keeps Send, Add and Convert | no code reference | Withdraw is reachable from the wallet detail. |
| N22 | Wallet | Select Network sheet: Base and Sui added to the model and served by the mock (resolved 2026-12-08). Network icons are exported SVG assets and built (2026-12-08) | no code reference | Resolved. |
| N23 | Wallet | Resolved 2026-12-08: deposit info values and the address per network come from the mock (GAPS S35); changing the network loads that network address | no code reference | Values were fixed in copy. |
| N33 | Wallet, Convert | Resolved 2026-12-08: Withdraw is not drawn on Stablecoin wallets and the Convert timer is removed (quote expiry is handled silently by requoting) | no code reference | Frames now show both. |
| N201 | Security | Resolved: Security switches built from frame 3772:61169 (Log in with PIN, Log in with Face ID). Face ID depends on PIN login (off disables Face ID, Face ID switch disabled while PIN login is off). PIN login off means the password login replaces the passcode screen (never no sign in), and turning it off asks for the PIN. | no code reference | Built as drawn. |

## 4. Extra states built from Mobbin references

These are states the design does not draw, built from a Mobbin finance reference instead of an invention. The designer can replace them with drawn versions.

| Id | Area | State | Reference |
|---|---|---|---|
| X1 | Send | Transfer processing result (title and body of the pending state, forced with Send outcome: timeout after commit in the debug switches) | https://mobbin.com/screens/e981b191-dfab-45c0-ad3e-f897c21afdb0 (Starling) |
| X2 | Money forms | Inline field errors from the mock under the field (add bank account, amount fields) instead of toasts | https://mobbin.com/screens/e3f739ff-492c-4508-9eda-18f19a2a8297 (Muse), https://mobbin.com/screens/146b111e-3ab8-4963-b769-fef94c300239 (On) |
| X3 | Team | Block confirmation sheet | https://mobbin.com/screens/133abeb9-94a7-4356-91e4-c540514c839a |
| X4 | Team | Remove team member confirmation sheet | https://mobbin.com/screens/f346fc2b-2ecc-4f28-ace7-89479ced4f03 |
| X9 | Account | Remove bank account confirmation sheet (same pattern as X4) | https://mobbin.com/screens/f346fc2b-2ecc-4f28-ace7-89479ced4f03 |
| X5 | Business KYB | Owners and directors added so far, listed above the owners form with edit and remove (collapses on remove) | https://mobbin.com/screens/b9e45b58-662b-486e-aed2-733bce82bb4e |
| X6 | KYC | "Details submitted" result after the last level page (in review until the mock decides) | https://mobbin.com/screens/46b7902e-44cb-46c6-91bf-5e436443ff3d (Rover), https://mobbin.com/screens/6d191470-8151-446c-a0ef-00c1a0cac89b (X) |
| X7 | Account, Security | Confirmation sheet before turning two-factor off (Deactivate 2FA?) | https://mobbin.com/screens/bedd0e09-9ff8-49fb-83b4-83adb154b198 (Phantom, Disable authentication confirm) |
| X8 | Login | One-time offer to turn on Face ID after the first successful sign in (Turn on, Maybe later) | https://mobbin.com/screens/95f70fff-ae5d-473f-a301-ec91fc221af7 (Lightyear), https://mobbin.com/screens/c9d3445b-9284-4289-98c7-af7ba0be0eb1 (Trust Wallet) |
