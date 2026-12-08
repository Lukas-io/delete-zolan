# PRD review

The PRD (Google Doc, as of 2026-12-08) was read against the latest Figma file (`LK3LLacuxoVVMxLmF965j9`) and the app. The Figma file decides the UI. A PRD point is used only when the design implies the behaviour and the point holds up as product and as engineering. 223 mobile requirements were checked; the admin dashboard is web work and out of scope here.

## Where the PRD contradicts the design (the design wins)

| PRD says | Design and app |
|---|---|
| 4 digit PIN everywhere | 6 digit PIN, served by the backend policy |
| Sign in code valid for 72 hours | Not in the design; login is password, then passcode with Face ID |
| Rate lock countdown on Convert, Send amount and Review | Timer removed in design v3; the app re-quotes silently and converts at the quoted rate |
| USD, GBP, EUR and CAD accounts in 2027 | USD, GBP and EUR accounts are drawn now and built; no CAD |
| Transaction statuses Processing, Successful, Failed, Refunded | Drawn statuses only; Refunded is not drawn |
| Currency first, then payment type, in Send | The design picks the payment type first |
| Balances hidden by default | Balances visible, with the eye toggle |
| Business and Individual as two apps | One app; the account type decides the side |

## Used, because the design implies it

| Point | Reason |
|---|---|
| Authenticator code at login when two factor is on | Without it two factor protects nothing; reuses the drawn code screen |
| Confirmation before turning two factor off | Destructive security action (built only with a Mobbin reference) |
| PIN to add a withdrawal bank account | A new withdrawal destination is the main path for draining a taken over account |
| New address after Level 2 approval sends Level 2 back to review | The address is that level's evidence |
| Home promo banner autoplay | The carousel is drawn, its behaviour is not |
| Conversion failed and transfer processing results | Money outcomes must never be ambiguous (built only with a Mobbin reference) |
| Prompt to turn on Face ID | The passcode screen draws the Face ID key but nothing enables it (Mobbin reference required) |
| Inline field errors | The user sees the fix where they type (Mobbin: Muse, On, OpenTable) |
| Transactions loaded page by page | Long histories otherwise load at once with no feedback |
| Send from a wallet starts in that currency | Removes a repeated choice |

## Rejected

| Point | Reason |
|---|---|
| Monthly SMS fee taken from the NGN wallet automatically | Consent and consumer protection risk; contradicts the drawn notification settings |
| Deposits below the minimum held for operations | Customer funds with no user path to recover them |
| Fuzzy name match rule on withdrawals | Vague and compliance owned; the drawn "will be flagged" note also tips off the user |
| Fee refunds | No rule for the exchange rate on refund or for duplicate refunds |
| Announcement modals | A separate product (targeting, approvals), not mobile V1 |
| Apple and Google sign in | No API, and account linking is not addressed |
| BVN from business owners | Design v3 removed BVN |
| Support via "Freshchats, Freshwater or Intercom" | Vague ("Freshwater" is not a product); the design names Intercom, which needs the client's app id |
| KYC rules in an external "Verification Levels for Individuals" document | The document was not supplied; levels follow the design and the backend |

## Not drawn, so listed as needed designs instead of built

Forgot PIN (N250), change email or phone (N251), two factor backup codes (N200), beneficiary details and send again (N252), convert inside Send when the balance is short (N253), KYB "more information needed" (N111), role based Business Home (N255), verified fields locked with a support link (N254). All ids are in [design/NEEDED.md](design/NEEDED.md).

## Waiting on designs under the contract

Payment approvals, invoice upload, accepting a team invite, receipts, the business switcher.
