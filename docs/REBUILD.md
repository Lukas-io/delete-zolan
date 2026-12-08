# Rebuild to the new design

The app is being rebuilt to the new Figma design, starting 2026-11-30. Phases 0 to 4 followed design v2 (file `VlWYlPKdYjbJtlv4a0XWPS`). From 2026-12-01 the target is design v3 (file `uuxgNtq5PHFYq8BlUnXsPv`): Payout is renamed Send, Personal KYC is reworked (in-app ID verification with NIN, proof of address, declarations), the BVN step and the Convert timer are gone. We evolve the existing code: keep what is independent of the design, rebuild the rest, delete what conflicts. Shared and Personal come first; Business follows later and must be able to slot in.

Data stays on mocks. The backend is not wired in until the product owner says so, but every model and mock follows the real API recorded in [api/ENDPOINTS.md](api/ENDPOINTS.md) and [api/DESIGN-MAP.md](api/DESIGN-MAP.md), so that wiring it in later is a swap of repositories, not a rewrite.

## Decisions

| Topic | Decision |
|---|---|
| Existing code | Evolve it. Keep the design system, the security core, module based GoRouter and mock mode. |
| Scope order | Shared and Personal first, Business later. |
| Conflicting logic | Delete it. No old and new versions side by side. |
| PIN on money actions | One small policy decides which actions need the PIN (Payout yes; Convert and Withdraw switchable in one place). |
| Features the new design does not show | Comment them out (entry points and routes), keep the code: trusted devices, the biometrics toggle in Security, receipt sharing, QR upload for Alipay and WeChat (the Send frames draw it again and Share receipt on the success screen, both are back). |
| States the design does not draw | Do not build them. Record them in "Needed designs" below for the designer. |

## Phases

| Phase | Scope | Status |
|---|---|---|
| 0a | Clean up: delete dead code, merge duplicates (filter sheets, verify sheets, format helpers, list screens), comment out off-design features, add the PIN policy, move toasts and user strings out of controllers. | done |
| 0b | State layer: models and mocks follow the API (KYC tiers, account type, six wallets with networks, quotes with server expiry), flow controllers live only while their flow is open, PaymentController split. | done |
| 1 | Entry: onboarding carousel, Individual or Business picker, sign up, login with passcode and Face ID, forgot password. | done (Personal) |
| 2 | Home, tab bar, wallets (request, BVN, account details, address and network), add money, transactions and filters, notifications. | done (Personal) |
| 3 | Convert, Withdraw, Payout (generic, Alipay, WeChat, other corridors as far as drawn), Rates and the waitlist. | done (Personal) |
| 4 | Personal KYC questionnaire, referrals, support, Account area (details, photo, address, beneficiaries, verification, security, bank accounts, notifications, statement, log out, delete). | done (Personal) |
| 5 | Design v3 on Personal: Send rename and Payment type, KYC rework, BVN step removed, timer removed, banner. | in progress |
| 6 | Business: carousel, sign up, KYB, home and wallets, account, business details, team members with roles. | planned |

## Latest design (file `LK3LLacuxoVVMxLmF965j9`, 2026-12-08)

Compared with v3: an Enable notifications step after PIN created in both sign up flows (built, it asks for push permission before the Account created sheet); two-factor authentication setup with an authenticator app (scan QR, enter code, enabled) in Personal and Business Account; a "No notification" empty state; a "The first deposit is free" add money sheet; Business transaction filters (Currency, Type, Date); the Business account picker moved into the Business onboarding section; the password rules list under Create password is gone; the loose "Pay suppliers anywhere" slide is gone.

## Push and crash reporting

Firebase project `zolan-technologies`. `ZlCrashReporter` (lib/core/services/zl_crash_reporter.dart) sends redacted crashes and `ZlLog` errors to Crashlytics, off in debug builds. `ZlPush` (lib/core/services/zl_push.dart) registers with Firebase Cloud Messaging after sign in, unregisters on sign out, shows a toast in the foreground and opens Notifications on tap. Server side is GAPS S16. iOS release builds need `ios/Firebase/prod/GoogleService-Info.plist` for `com.zolan`; the build stops with an error until it is added.

## TODOs in the code

Unfinished or deferred work is marked where it lives, with one line tagged comments. `grep -rn "TODO(" lib` lists them all.

| Tag | Meaning |
|---|---|
| `TODO(api)` | Mock behaviour or a model shape that changes when the real backend is wired in. |
| `TODO(design)` | Not drawn in the new design yet. Cite the "Needed designs" id (N1, N2, ...). |
| `TODO(rebuild)` | Planned for a later phase of this rebuild. |
| `TODO(suggest)` | An improvement noticed but not made. |
| `TODO(off-design)` | A feature commented out until the design includes it. |

## Needed designs

States and screens the app needs that the new design does not draw. Not built; listed for the designer.

| # | Area | Needed | Why |
|---|---|---|---|
| N1 | Login | Emailed sign in code screen after the password | The backend always emails a code on login (GAPS F3). |
| N2 | Login, sign up, forgot password | Error states: wrong password, wrong or expired code, email already used, too many attempts | Only unlabeled row variants exist. |
| N3 | KYC | Submitted, in review, approved and rejected screens after the questionnaire | The flow ends at the PEP page. |
| N4 | Transactions | Transaction detail fee row and the pending, failed and reversed variants. Recipient, rate, type, status, date, reference and description are drawn (frame 3472:11609) and built | The drawn detail has no fee and one status look. |
| N5 | Convert | Review step (and PIN, if the policy turns it on) | Payout has both, Convert has neither. |
| N6 | Withdraw | Review step, PIN and a complete success sentence ("You have withdrawn" stops short). Share receipt is drawn and built (2026-12-08) | Same as N5. |
| N7 | Payout | Amount, review, PIN and result for US, Euro, Africa, India, Hong Kong and Stablecoin corridors | Those groups stop at the pickers. |
| N8 | Notifications | List with real rows for For you and General. The tabs and the "No notification" empty state are drawn and built (resolved 2026-12-08); the rows are still not drawn | Frame has tabs and the empty state only. |
| N9 | Support, Terms | Real screens or confirmation that both open Intercom or a web page | Only notes and a stub frame. |
| N10 | Home | Loading and error states for balances and transactions | Not drawn. |
| N11 | Rates | Waitlist input (the copy asks what the user would send, but there is no field) and a fix for the double bottom bar | Kenya frame. |
| N12 | Copy | Personal screens carry Business sign up copy; sheets are titled "Wallet"; typos ("suucessful", "recipent", "Honk Kong", "Who are you send to?"); GBP success says NGN; password success says "Your transaction PIN is ready." | Copy defects across the file. |
| N13 | Security | Where the user turns Face ID on. The passcode screen shows Face ID, but no setting or prompt enables it, so the toggle stays hidden (off-design) and only earlier opt-ins work. | Face ID login is drawn, enabling it is not. |
| N14 | Onboarding, sign up | Where the user accepts Terms and Privacy Policy (the old line under the buttons was removed, nothing replaces it) | Legal consent is not drawn. |
| N15 | Login, passcode | Where the top right support chat icon opens when the user is signed out | Support is behind sign in. |
| N16 | Onboarding | Whether Switch to Zolan Business opens a Business carousel before the picker, and what Apple and Google sign in do | Business carousel is not inventoried, social sign in has no endpoint. |
| N17 | Sign up | Button label on the Account created sheet, and loading and error states for the PIN steps | Button text is hidden in the export. |
| N18 | Home | Resolved 2026-12-08: Withdraw is drawn on the Cash wallet detail (Send, Withdraw, Add, Convert) and built there; Home keeps Send, Add and Convert | Withdraw is reachable from the wallet detail. |
| N19 | Home | KYC card in review and failed states | Only the not started card is drawn. |
| N20 | Home | Icon for the Rewards chip | A coins glyph stands in. |
| N21 | Home | What a tap on a promo banner does. Autoplay is built (2026-12-08, interval served by the mock config, paused while touched, off with reduced motion) | Banner variants are drawn, the tap is not. |
| N22 | Wallet | Select Network sheet: Base and Sui added to the model and served by the mock (resolved 2026-12-08). Network icons are exported SVG assets and built (2026-12-08) | Resolved. |
| N23 | Wallet | Resolved 2026-12-08: deposit info values and the address per network come from the mock (GAPS S35); changing the network loads that network address | Values were fixed in copy. |
| N24 | Add money | Resolved 2026-12-08: "I have paid" is drawn again and built (closes the sheet and refreshes balances). Still needed: loading and error states for the bank account | The frame draws "I have paid". |
| N25 | Wallet | Wallets list screen is drawn and built (resolved 2026-12-08). Still needed: address creation loading state | Not drawn. |
| N26 | Transactions | List loading and error states, no results for a search or filter | Not drawn. |
| N27 | Transactions | Detail loading and error states | Not drawn. |
| N28 | Withdraw | Loading and error states of the saved bank account list | Not drawn. |
| N29 | Withdraw | Bank logos | A bank icon stands in. |
| N30 | Withdraw | Fee row, and what tapping "To" on the amount screen does | Not drawn. |
| N31 | Withdraw | Loading, error and no result states of Select bank | Not drawn. |
| N32 | Withdraw | Add account validation errors (bad number, name mismatch, already saved) and delete | Not drawn. |
| N33 | Wallet, Convert | Resolved 2026-12-08: Withdraw is not drawn on Stablecoin wallets and the Convert timer is removed (quote expiry is handled silently by requoting) | Frames now show both. |
| N34 | Payout | Edit action in the More sheet | Only Remove is drawn. |
| N35 | Payout | Flags for India, Hong Kong and euro countries | A globe icon stands in. |
| N36 | Payout | Amount, review, PIN and result for US, Euro, South Africa, Mobile money, Ghana, India, Hong Kong, Stablecoin (see N7) | Those flows stop at the pickers. |
| N37 | Payout | Empty state copy for No result in the currency picker | The frame reuses the recipient copy. |
| N38 | Payout | Alipay and WeChat end frames | They still show the PIN template. |
| N39 | Payout | Corridor entry for Mobile money and Ghana | No landing or currency frame. |
| N40 | Payout | Ghana labels two selects "Recipient type" (read as Account type) | Ambiguous. |
| N41 | Payout | US form draws First name, Last name and Recipient name together | Unclear which apply. |
| N42 | Payout | US state sheet | Select has a chevron but no sheet. |
| N43 | Payout | Bank name sheets repeat ACH and Wire transfer; Stablecoin Network sheet has 2 rows | Full lists unknown. |
| N44 | Payout | Validation error states for recipient fields | Not drawn. |
| N45 | Payout | Mobile money country sheet (Senegal drawn) | Not drawn. |
| N46 | Rates | List loading and error states | Not drawn. |
| N47 | Rates | No result in the currency sheet | Not drawn. |
| N48 | Rates | Stale rate indicator | Some rates are weeks old. |
| N49 | Rates | Payout select options in the calculator | Not drawn. |
| N50 | Rates | Rate loading and error, and a pay currency picker | Chip drawn with a chevron, no sheet. |
| N51 | Personal details | Utility bill upload accepting PDF, JPEG and PNG (only images can be picked today) | The upload box names three formats. |
| N52 | KYC | Real option list for the Nationality sheet (the frame lists business types) and for the Source of funds sheet (last row is a leftover) | Placeholder rows. |
| N53 | KYC | What Other (please specify) opens, loading and error states, leave confirmation | Not drawn. |
| N54 | Account | Terms & Privacy Policy as one row, and where each page opens | A sheet with two rows stands in. |
| N55 | Referral | Avatar images, reward currency, loading and error states | Hero uses icon avatars, rows show the reward in the stored currency. |
| N56 | Account | Bank account list loading and error states, confirmation before removing | Not drawn. |
| N57 | Personal details | Next of Kin validation errors and the phone prefix picker | The frame shows a prefix dropdown only. |
| N58 | Account | Delete account failure states and the final entry point (landing menu and Personal details both draw it) | Both are built. |
| N90 | Send | Flags for Andorra and the euro countries, India, Hong Kong and Senegal: drawn in the Send frames, no flag assets exist yet, the globe stands in (extends N35) | Assets missing. |
| N91 | Send | Placeholders and labels differ per corridor (Select recipient type, Recipient type, Select bank, Iban) and Euro Account name placeholder reads "Accont name"; the app follows the frames and fixes the typo | Copy inconsistencies. |
| N220 | Convert | Conversion failed result screen (not debited). No finance reference on Mobbin, so the failure shows inline under the amount | Only the success state is drawn. |
| N221 | Transactions | Paging footer: loading and retry rows when more transactions load at the end of the list. No finance reference on Mobbin, so the list loads in one page | Not drawn. |
| N59 | Push | What a tapped notification opens for each kind (transaction, KYC, security) and how a notification looks while the app is open (a toast stands in) | Only the Enable notifications step is drawn. |
| N100 | Home | What triggers the "The first deposit is free" sheet (built: once per session on Home for a verified user with no deposit) and the button typo "Fund ny wallet" (built as "Fund my wallet") | Trigger not drawn. |
| N101 | Wallets | Loading and error states of the Wallets list and what a failed account request shows | Not drawn. |
| N102 | Wallet | Request account sheet for NGN, EUR and GBP (fees, type) and loading and error states of the terms | Only the USD request is drawn. |
| N103 | Transactions | Type filter drawn with All type, Conversion, Withdrawal, Funding only, so Send transfers cannot be filtered | Send types are missing. |
| N104 | Withdraw | Fee row and loading state of the arrival time | Only To and Arrives are drawn. |
| N105 | Convert | Success copy: "suucessful" and "sent to the recipient's bank account" on both Convert and Convert crypto (app keeps its own wording) | Copy defect. |
| N150 | Rates | List titles mix codes and countries (USD, United Kingdom, Canada with the UAE flag, NGN, Kenya); the app shows country names with the right flags | Inconsistent frame. |
| N60 | Send | The Send tab draws a back arrow on its root screen (Who are you sending to?), which has nothing to go back to as a tab; the app hides it | Back on a tab root. |
| N61 | Send | Where the Payment type sheet opens: Send to new recipient on the list is assumed (China draws it after the currency list, Alipay and WeChat straight after the list) | Overlay frames sit out of order. |
| N62 | Send | Corridor, bank, network, country and state lists, fees and limits come from the mock catalog (GAPS S17), the drawn sheets show only a few rows | Full lists unknown. |
| N63 | Business information | The frame labels the first income select "Expected monthly income" but the sheet is Annual Turnover, and the Industry sheet lists Jewellery twice and shows a stray "Middle Name" search field | Label and list mismatches. |
| N64 | Business onboarding | What "Other (please specify)" opens in Company Type and Primary Source of Income; full option lists for Proof of Address and ID Document Type (the sheets are cut off at two rows) | Not drawn. |
| N65 | Business onboarding | In review and error states after Submit (the drawn end is the Verification completed sheet) | Not drawn. |
| N66 | Team | The Block and Remove confirmations (a confirm sheet stands in) | Not drawn. |
| N67 | Team | Status value on the member sheet reads "Unblock" for an active member (Active and Blocked stand in), and the blocked look of a list row | Frame 3791:77136 and the list are drawn for one state only. |
| N68 | Team | Where Remove team member lives (the row long press More sheet stands in), no result for a search, and loading and error states of the list | Remove is not drawn anywhere. |
| N69 | Add team member | Four filled frames keep a leftover progress bar under the back arrow (not built), and the validation errors (email already used, invalid email) are not drawn | Frames 3932:244471 to 3932:244734. |
| N110 | KYB | Leftover copy in the frames, not shown: the subtitle "Create your account to save your business profile and manage cross-border payments." under every step title, the BVN line "Dial *565*0# on your registered number..." on the upload source frames, and "₦23,000.00" and "Helper Text" in the owners frame. The owners upload box repeats the label "ID Document Type" (shown as "ID Document"). The Industry sheet shows a search field placeholder "Middle Name" (shown as Search) and lists Jewellery twice. | Copy defects in the Business information, address, document and owners frames. |
| N111 | KYB | Account verification rows while the steps are still open (Not started, Done), and a rejected state with a reason and a way to fix it | Only Verified and Under review are drawn, so the hub shows once the business is submitted. |
| N112 | KYB | Validation errors per field (email, ownership under 25% or over 100%, file too large or wrong type) and an upload failure state | Not drawn, a toast stands in. |
| N113 | KYB | State and Country lists (the frames show Lagos and Nigeria only) and what the Choose from file source opens on iOS and Android | Option lists unknown. |
| N130 | Onboarding | The Personal and Business segment on the carousel and the account type picker overlap: the picker frames start with nothing selected in both sections, so the segment choice does not preselect it | Picker built as drawn, unselected. |
| N131 | Sign up (Business) | The first Business details frame reads "Select industry" under both selects while the filled frames and sheets read "What do you want to do on Zolan?" and "How did you hear about Zolan?"; the app shows "Select". Validation errors for the business name and the two selects are not drawn | Placeholder mismatch, no error states. |
| N132 | Onboarding (Business) | The "Get paid in USD, GBP, and EUR" art is vector only in the file, rebuilt in Flutter (cards, flags and amounts are illustrative copy) | No exported asset. |
| N133 | Sign up (Business) | The Business sign up frames show the Personal subtitle "Create your account to save your business profile and manage cross-border payments." on every step (kept neutral, see N12) | Copy defect. |

| N120 | Business gate | "Verify your account / complete our kyc process" (frames 3776:126106 and 3833:135055, greeting Hi, Ebube) is Personal copy. A Business user is sent to KYB; a notice sheet titled "Verify your business" stands in. Also the Business Home KYC leftover card in frame 3776:128207 ("Complete your KYC", no Rewards chip) | Personal leftovers inside the Business frames. |
| N121 | Business Home | KYB card failed state, and the Verification completed moment on Home when KYB turns verified (the sheet is drawn at 3788:49894 in KYB) | Only the not started card is drawn. |
| N160 | Wallet | Wallet detail is drawn without the Cash/Stablecoin tabs and pager dots in every foreground frame (Personal and Business), while the blurred backgrounds behind the account details sheets still show the tabbed version. Built without tabs, one wallet per screen, opened from Home or the Wallets list | Two versions in the file, confirm the untabbed one. |
| N161 | Business Send | The bank transfer success mark is a flat blue badge on Business and a cyan gradient on Personal (built per side); the Business frames also keep the leftover subtitle "Create your account to save your business profile..." under every step title (not shown) | Art differs, copy leftover. |
| N162 | Transactions | The filtered result frame shows a CNY chip although the Currency list has no CNY, and red amounts with a plus sign (Funding, pending) | Chips and signs do not follow the filter sheet. |
| N70 | KYC | Number pages for the Passport and Driver License choices (only the NIN page is drawn) | Stand in pages built from the NIN page. |
| N71 | KYC | Options of the Proof of address type sheet (only Utility bill is named) | Stand in options. |
| N72 | KYC | The second label on ID Verification reads Country above Select document type | Built as Document type. |
| N73 | Account | Two-factor authentication once enabled: the Deactivate 2FA screen is drawn (frame 3992:170478, built on the intro screen), the confirmation before turning it off is built from a Mobbin reference (2026-12-08), the wrong-code state is not drawn | The code screen shows the mock's message under the boxes and shakes. |
| N140 | Account | What Switch to Zolan Business and Switch to Zolan Individual do (Personal and Business landing rows), and whether they ask for confirmation | The Log out sheet stands in, the other side is a separate account. |
| N141 | Account | Personal and Business details draw a chevron on Country, but not where it leads (country list or fixed) | Built as a plain row. |
| N142 | Account | Account landing frames end at Log out: Delete account lives only on the details screens; Business Contact details show a Next of Kin row that the Business frames do not explain (Business owner or the business) | Next of Kin edits the signed in owner. |
| N240 | Account (Business) | Add team member draws a progress bar under the top bar (Edit team member does not) and the Team member sheet shows Unblock as the Status value | Built with no progress bar and Active or Blocked as the status. |
| N241 | Business onboarding | Account verification frame shows Verified on Business information and Under review on the other three cards at once, with no state for a step that is not yet done | Built as one status for all cards once submitted. |
| N74 | Auth | Create password draws rule chips, while the brief says the list was removed | Chips built as drawn, rules served by the mock. |
| N75 | Account | Notification channels: charge details and failure state | Toggle settles, failure shows a notice and reverts. |
| N76 | Account | Add bank account: the account name now comes from a lookup through the mock (2026-12-08). Still needed: loading and failure states of the lookup | Lookup state not drawn. |
| N80 | KYC | Account verification cards for Not verified, Rejected (with a reason) and Locked levels | Only Verified and Under review are drawn. |

Send pass (2026-12-08, Figma section Send 3833:112604): the Send tab is the recipient list (All, flag chips, More sheet with Remove), Send to new recipient opens the Payment type sheet (Bank Account, Alipay, WeChat), then the currency list for Bank Account. China, Alipay and WeChat run on to amount, review, PIN, success and failure as drawn. US, Euro, South Africa, Mobile money, Ghana, India, Hong Kong and Stablecoin are drawn only down to the recipient form and its sheets, so N7 and N36 stay open (the app continues them through the same amount, review and PIN steps). N34, N37 and N38 are unchanged by the new frames. N39 is resolved for entry (the Payment type sheet plus the currency list picks the corridor); Mobile money and Ghana still have no own landing frame, they follow the picked currency.

| N200 | Login | The authenticator code screen is drawn only inside two-factor setup. At login it is reused as is (title, six boxes, Continue); no way out when the authenticator is lost (use a backup code, contact support) | Login challenge reuses the setup screen. |
| N201 | Security | Frame 3772:61169 draws Change Password, Log in with PIN (switch), Change Zolan PIN, Log in with Face ID (switch), Two-factor Authentication. The app shows Change Password, Change Zolan PIN, Two-factor Authentication: the Face ID switch stays commented out (owner decision pending, extends N13) and what Log in with PIN off means (password at the lock screen?) is not specified | Two switch rows are not built. |
| N202 | Account | Two-factor frame 2fa/3974:164336 draws an older intro with three rows (authenticator, Email address, Enter Verification code, each with a chevron and "Receive OTP via ..." text). The Account frames 3990:170048 and 3992:170478 draw two rows without chevrons. The app follows the Account frames | Two versions in the file. |
| N203 | Account | Wording of the notice when a new address sends proof of address back to review, and whether the user is warned before saving | Toast "Address saved. Proof of address is back in review." stands in. |
| N204 | Account | Validation messages for postal code, Next of Kin email and phone (inline under the field, like the Forgot password email error) | Built with stand-in wording served by the mock. |

Add to this table whenever a build step finds a missing state. Do not invent the screen.

## Follow-ups from the final simulator pass (2026-12-01)

All Personal flows pass on the iOS simulator (mock data). Open items noticed but not changed:

- [x] Multi-select sheets in the KYC questionnaire close only by the X: the latest design draws the X only, kept.
- [x] "Account name" in Add bank account now comes from a name lookup (2026-12-08).
- [x] The stablecoin address now changes with the network (mock derives one address per network).
- [ ] The mock persona's name differs between wallet account details and Account (two seeds in the mock layer).
- [x] After the KYC questionnaire, Home went straight to verified: submitting now puts the level in review and the mock decides after a delay.
- [ ] Account rows use icons in grey circles; the frame draws plain blue outline icons.

## Extra states (Mobbin backed)

| Area | State | mobbin_url |
|---|---|---|
| Send | Transfer processing result (title and body of the pending state, forced with Send outcome: timeout after commit in the debug switches) | https://mobbin.com/screens/e981b191-dfab-45c0-ad3e-f897c21afdb0 (Starling) |
| Money forms | Inline field errors from the mock under the field (add bank account, amount fields) instead of toasts | https://mobbin.com/screens/e3f739ff-492c-4508-9eda-18f19a2a8297 (Muse), https://mobbin.com/screens/146b111e-3ab8-4963-b769-fef94c300239 (On) |
| Team | Block confirmation sheet | https://mobbin.com/screens/133abeb9-94a7-4356-91e4-c540514c839a |
| Team | Remove team member confirmation sheet | https://mobbin.com/screens/f346fc2b-2ecc-4f28-ace7-89479ced4f03 |
| Business KYB | Owners and directors added so far, listed above the owners form with edit and remove (collapses on remove) | https://mobbin.com/screens/b9e45b58-662b-486e-aed2-733bce82bb4e |
| KYC | "Details submitted" result after the last level page (in review until the mock decides) | https://mobbin.com/screens/46b7902e-44cb-46c6-91bf-5e436443ff3d (Rover), https://mobbin.com/screens/6d191470-8151-446c-a0ef-00c1a0cac89b (X) |
| Account, Security | Confirmation sheet before turning two-factor off (Deactivate 2FA?) | https://mobbin.com/screens/bedd0e09-9ff8-49fb-83b4-83adb154b198 (Phantom, Disable authentication confirm) |
| Login | One-time offer to turn on Face ID after the first successful sign in (Turn on, Maybe later) | https://mobbin.com/screens/95f70fff-ae5d-473f-a301-ec91fc221af7 (Lightyear), https://mobbin.com/screens/c9d3445b-9284-4289-98c7-af7ba0be0eb1 (Trust Wallet) |
| Forms | Validation errors inline under the field, not as toasts | https://mobbin.com/screens/e3f739ff-492c-4508-9eda-18f19a2a8297 (Muse), https://mobbin.com/screens/146b111e-3ab8-4963-b769-fef94c300239 (On), https://mobbin.com/screens/5a72c820-f2b7-4a0d-9453-7dce93a9cf42 (OpenTable, code entry) |
- [x] KYC progress bar sits under the top bar, not inline beside the back arrow: now inline in the top bar, as drawn.
