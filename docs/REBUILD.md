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
| Features the new design does not show | Comment them out (entry points and routes), keep the code: trusted devices, the biometrics toggle in Security, receipt sharing, QR upload for Alipay and WeChat. |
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
| N4 | Transactions | Transaction detail with status, fee, rate, reference and recipient; pending, failed and reversed variants | The drawn detail has one amount only. |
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
| N21 | Home | Promo banner autoplay and what a tap does | Banner variants are drawn, behaviour is not. |
| N22 | Wallet | Select Network sheet: Base and Sui added to the model and served by the mock (resolved 2026-12-08). Still needed: network icons as exported assets (the frame draws them) | The icons are only vector symbols in the file. |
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
| N59 | Push | What a tapped notification opens for each kind (transaction, KYC, security) and how a notification looks while the app is open (a toast stands in) | Only the Enable notifications step is drawn. |
| N100 | Home | What triggers the "The first deposit is free" sheet (built: once per session on Home for a verified user with no deposit) and the button typo "Fund ny wallet" (built as "Fund my wallet") | Trigger not drawn. |
| N101 | Wallets | Loading and error states of the Wallets list and what a failed account request shows | Not drawn. |
| N102 | Wallet | Request account sheet for NGN, EUR and GBP (fees, type) and loading and error states of the terms | Only the USD request is drawn. |
| N103 | Transactions | Type filter drawn with All type, Conversion, Withdrawal, Funding only, so Send transfers cannot be filtered | Send types are missing. |
| N104 | Withdraw | Fee row and loading state of the arrival time | Only To and Arrives are drawn. |
| N105 | Convert | Success copy: "suucessful" and "sent to the recipient's bank account" on both Convert and Convert crypto (app keeps its own wording) | Copy defect. |

Add to this table whenever a build step finds a missing state. Do not invent the screen.

## Follow-ups from the final simulator pass (2026-12-01)

All Personal flows pass on the iOS simulator (mock data). Open items noticed but not changed:

- [ ] Multi-select sheets in the KYC questionnaire close only by the X; no Done button is drawn (design or a small fix).
- [ ] "Account name" in Add bank account is typed by hand; it should come from a name lookup like Payout does.
- [x] The stablecoin address now changes with the network (mock derives one address per network).
- [ ] The mock persona's name differs between wallet account details and Account (two seeds in the mock layer).
- [ ] After the KYC questionnaire, Home went straight to verified without showing the pending state in the mock.
- [ ] Account rows use icons in grey circles; the frame draws plain blue outline icons.
- [ ] KYC progress bar sits under the top bar, not inline beside the back arrow.
