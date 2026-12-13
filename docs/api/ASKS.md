# Backend asks from the mobile app

This is the list of things the mobile app needs from the backend, written from the point of view of the person using the app. Each ask says what we want, where in the app it shows up, why it matters, how the screen uses it, and how we would like it to reach the phone. Nothing here tells the backend how to build anything. The refs point to rows in `docs/api/GAPS.md`, where the technical detail lives. Asks marked "unverified" could not be fully checked against the live server yet. Priority: Blocking means a flow cannot finish without it (money movement, verification, sign in). High means the flow works but shows guessed or local data. Normal is everything else.

| # | Title | Priority | Side |
|---|---|---|---|
| A1 | Sign in with a code (email or authenticator app) | Blocking | Both |
| A2 | Transaction PIN checked by the server | Blocking | Both |
| A3 | Identity check with the face verification partner | Blocking | Personal |
| A4 | Personal verification questions | Blocking | Personal |
| A5 | Deposits that land and show up | Blocking | Both |
| A6 | Withdraw to a bank account, start to finish | Blocking | Both |
| A7 | Send a payment, start to finish | Blocking | Both |
| A8 | Convert between any two wallets | Blocking | Both |
| A9 | Business verification (KYB), start to finish | Blocking | Business |
| A10 | Sign in with Apple and Google | High | Both |
| A11 | Sign in with a phone number | High | Both |
| A12 | Sign up and first questions that match the design | High | Both |
| A13 | Authenticator app two-factor: turn on and off | High | Both |
| A14 | Staying signed in and signing out safely | High | Both |
| A15 | Clear reasons for every error | High | Both |
| A16 | What the user is allowed to do, with the reason | High | Both |
| A17 | Force update, maintenance and switched-off channels | High | Both |
| A18 | Proof of address and review results | High | Personal |
| A19 | Wallets for a brand new user | High | Both |
| A20 | Stablecoin wallets and deposit details (unverified) | High | Both |
| A21 | GBP and EUR accounts and account terms | High | Personal |
| A22 | Total portfolio value | High | Both |
| A23 | Transaction list with filters and paging | High | Both |
| A24 | Notifications list and unread count | High | Both |
| A25 | Push notifications that open the right screen | High | Both |
| A26 | Saved bank accounts | High | Both |
| A27 | Holder name check before saving or paying | High | Both |
| A28 | Balance and limit checks on the review screen (unverified) | High | Both |
| A29 | Safe retries for send and convert | High | Both |
| A30 | Find another Zolan user | High | Both |
| A31 | Saved recipients | High | Both |
| A32 | Rates with fees and open corridors | High | Both |
| A33 | Profile photo, address and next of kin | High | Personal |
| A34 | Delete account | High | Both |
| A35 | Team members and roles | High | Business |
| A36 | Business name and verification status on Home | High | Business |
| A37 | Business wallets and history kept separate | High | Business |
| A38 | Business forms: option lists and field errors | High | Business |
| A39 | Telling the phone when verification finishes | High | Business |
| A40 | Countries, timings and upload rules | Normal | Both |
| A41 | Password and PIN rules, code length | Normal | Both |
| A42 | Device safety signals | Normal | Both |
| A43 | First deposit free offer | Normal | Personal |
| A44 | Home promo banners | Normal | Both |
| A45 | Report a transaction | Normal | Both |
| A46 | Receipt or proof of payment | Normal | Both |
| A47 | Statement export | Normal | Both |
| A48 | Alipay and WeChat QR code reading | Normal | Personal |
| A49 | Corridor waitlist | Normal | Personal |
| A50 | Notification channels | Normal | Personal |
| A51 | Rewards and referrals | Normal | Personal |
| A52 | Trusted devices | Normal | Both |
| A53 | Changing the address after verification (unverified) | Normal | Personal |
| A54 | Changing one business detail after verification (unverified) | Normal | Business |
| A55 | Second person approves a payout | Normal | Business |
| A56 | Sign up and sign in answers that do not leak | Normal | Both |
| A57 | Checks on China sender details | Normal | Personal |

## Blocking

### A1. Sign in with a code (email or authenticator app)  ·  Priority: Blocking  ·  Both  ·  Refs: S81, F3
- **What we want:** When a user has two-factor on, signing in should ask for a code and only open the session once the code is right. This covers the code sent by email and the code from an authenticator app.
- **Where:** Login > password step, then Login > Code screen.
- **Why:** Today the app goes from password straight in. The server already asks for an emailed code, so the app cannot finish sign in for those users. Authenticator users have no path at all, so the app fakes the challenge.
- **How it's used and what it touches:** After the password the app shows the code screen, with a resend countdown. A right code opens Home. Connects with A13 (setting it up), A14 (session life) and A15 (wrong code, too many tries).
- **Preferred delivery:** The password step says clearly that a code is needed, which kind, and how long until a resend. The code step returns the signed in session. Wrong code errors carry a short message to show as-is and a code we can branch on.

### A2. Transaction PIN checked by the server  ·  Priority: Blocking  ·  Both  ·  Refs: S95, S70, S91, M2, M7, E6, E9
- **What we want:** The server decides whether a PIN is right, counts wrong tries, and locks the user out after too many. It should also say, for each money action, whether a PIN is needed.
- **Where:** Sign up > Create PIN, Account > Security > Change PIN, the PIN step in Send, Convert and Withdraw, Account > Bank accounts > Add bank account, and the Lock screen.
- **Why:** The app counts attempts itself (limit 5) and decides alone when to ask for a PIN. Convert and some payments ask for a PIN in the design, but the server does not check one there. A wrong current PIN also answers differently from other wrong passwords.
- **How it's used and what it touches:** Each PIN sheet sends the PIN with the action it protects. A locked PIN ends the session and sends the user to sign in. Connects with A7, A8, A26, A15 and A41 (PIN rules).
- **Preferred delivery:** A way to check a PIN on its own, a remaining tries count we can show, and a clear locked answer. One consistent wrong-credential answer for all PIN screens.

### A3. Identity check with the face verification partner  ·  Priority: Blocking  ·  Personal  ·  Refs: F7, E19
- **What we want:** The user can complete the first level of identity verification inside the app: enter their ID number, agree to the consent, do the face check, and see the result.
- **Where:** Home > Verify card > KYC > Level 1.
- **Why:** This step blocks every money flow. The app has an entry point but no ID number field, no consent step and no way to open the partner's face check. The server also accepts "finished" from the phone without proof the check ran.
- **How it's used and what it touches:** The app collects the ID number and consent, opens the partner's check, then waits for the real result. Passing unlocks A5, A6, A7 and A8. Connects with A16.
- **Preferred delivery:** What the app needs to open the check, in one response. The final result (passed, in review, failed with a reason, can retry) is decided by the server, not by the phone, and reaches the phone without a manual refresh.

### A4. Personal verification questions  ·  Priority: Blocking  ·  Personal  ·  Refs: S8, S20, F8
- **What we want:** The server defines and accepts the personal verification questions: employment status, monthly income, source of funds, source of wealth, years earning, intended use, expected monthly volume, average amount, frequency, who the user transacts for, usual recipients and main transfer purpose. It also confirms the phone number with a text code during verification.
- **Where:** Home > Verify card > KYC form pages, and the phone code step.
- **Why:** No part of the server names these questions today, so the app cannot send the answers. The page order, fields and option lists live in the app, so any change needs an app release.
- **How it's used and what it touches:** The app draws each page from what the server says, saves progress as the user goes, and submits at the end. Connects with A3, A18 and A40.
- **Preferred delivery:** The whole form (pages, order, questions, answer options and which pages depend on earlier answers) in one response, in display order, with display-ready labels. Progress saved so the user can leave and come back. Field errors carry a short message we show under the field.

### A5. Deposits that land and show up  ·  Priority: Blocking  ·  Both  ·  Refs: S102
- **What we want:** When a deposit arrives from the bank or the chain, the user sees the new transaction and the new balance without doing anything.
- **Where:** Wallets > Add money > "I have paid", then Home and Wallets.
- **Why:** The app polls after the user taps "I have paid". In the mock the deposit lands after a delay. Without a real signal the user stares at a spinner.
- **How it's used and what it touches:** The pending deposit turns into a completed one and the balance updates. Connects with A24 and A25 (a notification when it lands), A20 and A23.
- **Preferred delivery:** A status that changes over time (waiting, received, failed) and reaches the phone without a refresh, with a stable id per transaction so the list can update in place.

### A6. Withdraw to a bank account, start to finish  ·  Priority: Blocking  ·  Both  ·  Refs: S11, S39
- **What we want:** The user can withdraw from a wallet to a saved bank account, see the fee and arrival time first, confirm with a PIN, and see the result.
- **Where:** Wallets > Withdraw > Select bank account > Amount > Review > PIN > Success.
- **Why:** The screens exist and run on a mock. The real withdrawal could not be mapped, so no real money can move. The amount screen shows "Arrives in 1 to 2 business days" from a local guess.
- **How it's used and what it touches:** The amount screen shows fee and arrival time for the chosen currency, the review screen confirms, the success screen shows the outcome. Connects with A2, A26, A27, A28 and A29.
- **Preferred delivery:** Display-ready fee, arrival time and totals, formatted per currency. The outcome is a status that changes over time and reaches the phone without a refresh.

### A7. Send a payment, start to finish  ·  Priority: Blocking  ·  Both  ·  Refs: S17, S68, M3, F1
- **What we want:** The user can pay someone abroad through each route the app offers: bank account, wallet, Alipay, WeChat and crypto. For each route the server tells the app what to ask for and what the limits and fees are.
- **Where:** Send > Currency > Recipient > Recipient details > Amount > Review > PIN > Success (or Failed).
- **Why:** The recipient form (country, recipient type, payment type, bank, account type, network, state) and the rules for account number length and format are kept in the app. The real payment could not be mapped from the server's answers, so no real payment can go out. The China flow also has extra steps (invoice, receipt) with no screen.
- **How it's used and what it touches:** Each choice on the form changes what the next screen asks. The review screen shows the fee, rate and total, then the PIN is entered. Connects with A2, A27, A28, A29, A31 and A32.
- **Preferred delivery:** Everything one screen needs in a single response, already in display order: which questions to ask for the chosen route, the options for each, the limits, and the rules for each answer, so the phone does not guess. Errors say which field is wrong.

### A8. Convert between any two wallets  ·  Priority: Blocking  ·  Both  ·  Refs: M1, E5
- **What we want:** The user can convert between any two wallets they hold, not only naira and yuan. The estimate and the final quote should agree.
- **Where:** Wallets > Convert > Success.
- **Why:** The app lets the user pick any pair. Every dollar pair is refused today. The estimate and the quote also show different rates for the same pair.
- **How it's used and what it touches:** The screen shows the rate, fee and the amount received, with a countdown until the quote ends. Connects with A2, A28 and A29.
- **Preferred delivery:** A quote with display-ready amounts and rate, and a clear expiry time. The same numbers on the estimate and on the quote.

### A9. Business verification (KYB), start to finish  ·  Priority: Blocking  ·  Business  ·  Refs: BZ1, BZ3, B6, F2
- **What we want:** A business can submit its profile, address, owners and directors, and documents, and see its verification status. Owners should be able to be invited to verify themselves.
- **Where:** Business onboarding > Business information, Business address, Who owns or controls this business, Upload business document, and Account > Verification.
- **Why:** The design collects company type, industry, turnover, source of income, monthly volume, payouts per month, address and one document. The server wants other things and has no turnover or payouts field, and it is not clear which verification route a business should use. No screen exists for inviting an owner.
- **How it's used and what it touches:** The app collects the answers over several pages and submits once. Connects with A38 (option lists and errors), A39 (the result) and A36.
- **Preferred delivery:** One agreed route for the business, with progress that can be saved and resumed. Display-ready status. Errors say which field and why.

## High

### A10. Sign in with Apple and Google  ·  Priority: High  ·  Both  ·  Refs: S93
- **What we want:** Users can sign in or sign up with Apple or Google.
- **Where:** Sign in sheet and Sign up.
- **Why:** Both buttons are drawn but do nothing. It is not defined what happens when the email already has a password account, or how a new Apple or Google user gives a phone number, PIN and account type.
- **How it's used and what it touches:** After the Apple or Google sheet the user either lands on Home or continues the missing sign up steps. Connects with A12 and A2.
- **Preferred delivery:** A clear answer after the identity check that says which steps the user still owes, and a normal signed in session when none.

### A11. Sign in with a phone number  ·  Priority: High  ·  Both  ·  Refs: S107
- **What we want:** Either sign in with a phone number works, or we remove the option from the screen.
- **Where:** Login.
- **Why:** The login field accepts a phone number as well as an email, but the server only knows emails.
- **How it's used and what it touches:** The user types one or the other and continues to the password and code steps (A1).
- **Preferred delivery:** A decision from the backend developer. If supported, the same steps and errors as email sign in.

### A12. Sign up and first questions that match the design  ·  Priority: High  ·  Both  ·  Refs: B1, B2, B3, B4, B5, BZ30
- **What we want:** Sign up collects what the design asks for, in the order the design asks it. The server knows if the user is Individual or Business, and takes the first-time questions the design shows.
- **Where:** Onboarding > Account type, Sign up (email, code, details, password, PIN) and the first questions (what do you want to do on Zolan, how did you hear about Zolan, country).
- **Why:** The design checks the email first and collects details later. The server wants everything in one go. The server needs a business name for everyone and a list of interests, and it is not clear how it tells Individual from Business or what format a country should have. The Business details step (business name, interest, how they heard) has no matching place.
- **How it's used and what it touches:** The user moves page by page and each page is saved before the next. Connects with A10, A41 and A56.
- **Preferred delivery:** Steps that can be saved one at a time, the option lists for the first questions served with display-ready labels, and errors that say which field is wrong.

### A13. Authenticator app two-factor: turn on and off  ·  Priority: High  ·  Both  ·  Refs: S21, S55
- **What we want:** The user can set up two-factor with an authenticator app, confirm it with a six digit code, and turn it off again.
- **Where:** Account > Security > Two-factor, including Deactivate.
- **Why:** Email two-factor exists. The authenticator option is a mock today, so a user cannot actually protect their account with it.
- **How it's used and what it touches:** The app shows the setup code or QR, asks for a code to confirm, then shows the new state. Turning it off asks for the password or PIN. Connects with A1.
- **Preferred delivery:** Everything the setup screen shows in one response (what to scan and what to type by hand). A clear on or off state after each change.

### A14. Staying signed in and signing out safely  ·  Priority: High  ·  Both  ·  Refs: S97, E7, E11, E12
- **What we want:** Restoring a session on app start, signing out this device, and signing out everywhere all work as users expect. After a password change or reset, old sessions should stop working.
- **Where:** App start, Lock screen, Account > Security > Sign out, Change password.
- **Why:** An ordinary sign out can leave the session alive. Every expired session reads as "reuse detected", so the app cannot tell a real alarm from a normal expired one. A password change leaves old sessions open.
- **How it's used and what it touches:** The app restores the user quietly, or shows a clear "signed out" message. Connects with A15.
- **Preferred delivery:** Distinct answers for expired, signed out, revoked and suspended, each with a message we can show and a code we can branch on.

### A15. Clear reasons for every error  ·  Priority: High  ·  Both  ·  Refs: S94, E10, E17
- **What we want:** Every error the app has to react to says why in a way we can act on, not only in a sentence.
- **Where:** Everywhere. Examples: session expired, account suspended, wrong or locked PIN, extra check needed, too many tries (and when to retry), limit reached, new recipient or new device waiting period, device restricted, channel switched off, update required, maintenance, quote expired, repeated request, name not found, account still has balance, account still has pending payments.
- **Why:** Only two errors carry a code today. The app would have to match on wording. A broken request also answers as a server crash.
- **How it's used and what it touches:** The app shows the message as-is and decides what to do next by the code (sign in again, show a notice, offer retry). Connects with almost every ask.
- **Preferred delivery:** Errors carrying a short message we can show as-is and a code we can branch on. Field errors say which field. Same shape in every flow.

### A16. What the user is allowed to do, with the reason  ·  Priority: High  ·  Both  ·  Refs: S99, S74
- **What we want:** For each money action (send, convert, add money, create account, withdraw, add recipient, add bank account, export statement), the server tells the app if it is allowed now, and if not, why. It also says whether verification is complete and whether to show the verify card.
- **Where:** Home (verify card and action buttons), Send, Convert, Withdraw, Add money.
- **Why:** The app guesses from the verification level and local switches. The server only refuses when the user is already in the flow.
- **How it's used and what it touches:** Buttons are enabled or disabled up front, with a notice that explains the reason and what to do. Connects with A3, A17 and A42.
- **Preferred delivery:** One answer for the whole app that says allowed or not per action, with a reason and a short message, and how long it can be trusted.

### A17. Force update, maintenance and switched-off channels  ·  Priority: High  ·  Both  ·  Refs: S100
- **What we want:** The app learns, at start and while it runs, whether this version is too old, whether the service is in maintenance, whether a notice should show, and which channels (bank, Alipay, WeChat, crypto, convert) are switched off.
- **Where:** App start, Home banner, Convert, Send.
- **Why:** Today these are local switches. Without them the team cannot stop an old version or close a channel in an emergency.
- **How it's used and what it touches:** An old version sees a blocking update screen. A closed channel is greyed with a message. Connects with A16 and A40.
- **Preferred delivery:** One small answer the app can read at start and re-read every few minutes, with display-ready messages.

### A18. Proof of address and review results  ·  Priority: High  ·  Personal  ·  Refs: S18, S19
- **What we want:** The user can submit their address and proof document for level 2, and see in plain words why a submission was rejected and how to try again. This also applies to the review result of the higher levels.
- **Where:** Home > Verify card > KYC > Level 2 (Proof of address), Account > Verification.
- **Why:** The exact fields and the rejection reasons are not proven, so the app cannot show what went wrong or offer a retry.
- **How it's used and what it touches:** The user uploads a PDF, JPEG or PNG, waits, then sees verified, in review or rejected with a reason. Connects with A3, A4, A16 and A53.
- **Preferred delivery:** A status that changes over time and reaches the phone without a refresh. Rejection reasons as display-ready text, with whether the user can retry.

### A19. Wallets for a brand new user  ·  Priority: High  ·  Both  ·  Refs: S6, S66, F4
- **What we want:** A new user has their wallets ready as soon as they see Home. The app also gets the list of wallet currencies (names, symbol, decimals, which ones are stablecoins, which is the default to convert into and to fund with), including the yuan wallet.
- **Where:** Home, Wallets, Convert.
- **Why:** The app shows wallets straight away but the server gives a new user none. The currency list is served by the app itself today.
- **How it's used and what it touches:** Home and Wallets draw the cards in the order given. Connects with A20, A21 and A22.
- **Preferred delivery:** Everything the wallets screen shows in one response, already in display order, with display-ready amounts formatted per currency and a stable id per wallet.

### A20. Stablecoin wallets and deposit details (unverified)  ·  Priority: High  ·  Both  ·  Refs: S5, S35
- **What we want:** Users can hold and receive USDT and USDC. When adding money in a stablecoin the screen shows the supported networks (Solana, Polygon, Ethereum, Base, Sui, BNB Smart Chain), the address to pay to on the chosen network, the minimum deposit, the fee, the rate and how long it takes. The same choice of cash or stablecoin balance exists on payout.
- **Where:** Wallets > Add USDT or Add USDC > Select network, Send > Currency (Stablecoin group), Payout > Select balance.
- **Why:** The server names only three wallet currencies. The new design adds stablecoins, networks and a choice of balance on onboarding, payout and deposit, all answered by the mock.
- **How it's used and what it touches:** The user picks a network and sees the address to copy. Connects with A5, A19, A7.
- **Preferred delivery:** The networks, then everything the address screen shows for the chosen network in one response, with display-ready fee, rate and time.

### A21. GBP and EUR accounts and account terms  ·  Priority: High  ·  Personal  ·  Refs: S15, S36
- **What we want:** The user can ask for a pound or euro account and see their account details. The request sheet shows the account types per currency (for example ACH and wire for dollars), the maintenance fee, the transaction fee range and whether a currency is available or "Coming soon".
- **Where:** Wallets > Get account (Request for GBP account, Request for EUR account), Account details.
- **Why:** Every currency list the server gives names only naira, dollar and yuan. The terms are written in the app.
- **How it's used and what it touches:** The user reads the terms and requests the account. Connects with A19 and A16.
- **Preferred delivery:** Display-ready terms per currency, and a request status that changes over time and reaches the phone without a refresh.

### A22. Total portfolio value  ·  Priority: High  ·  Both  ·  Refs: S103
- **What we want:** Home shows one total across all wallets in a single display currency, and a value per wallet.
- **Where:** Home.
- **Why:** The app adds the wallets up using its own rate table. It is unproven that the server can give the total.
- **How it's used and what it touches:** The big balance on Home. Connects with A19 and A32.
- **Preferred delivery:** Display-ready total and per wallet values, formatted per currency, using the same rates the user will get when converting.

### A23. Transaction list with filters and paging  ·  Priority: High  ·  Both  ·  Refs: S38, S113, M4, E3
- **What we want:** The list of transactions loads as the user scrolls, newest first, and filters by currency, type, status and date. The filter sheet shows only options that exist.
- **Where:** Home > Transactions, Filters sheet.
- **Why:** The app fetches the latest 200 and filters on the phone. Some filters crash on the server and the date filter has no known form.
- **How it's used and what it touches:** Pull to refresh, scroll to load more, tap a row to open Transaction detail (A45, A46). Connects with A5 and A47.
- **Preferred delivery:** Paged so the list loads as the user scrolls, newest first, stable order. A stable id per item so a list can update in place. A bad filter gives a clear error, not a crash.

### A24. Notifications list and unread count  ·  Priority: High  ·  Both  ·  Refs: S2, S40
- **What we want:** The notifications screen shows the user's notifications in the right tab (For you, General), they can mark all as read, and Home shows the unread count.
- **Where:** Home > Notifications and the Home bell.
- **Why:** The app builds this from transaction data today. There is no way to know which tab a notification belongs in.
- **How it's used and what it touches:** Opening a row goes to what it is about. Connects with A25 and A51.
- **Preferred delivery:** Paged, newest first, with a stable id per item and the tab each belongs to. The unread count updates without a refresh.

### A25. Push notifications that open the right screen  ·  Priority: High  ·  Both  ·  Refs: S16
- **What we want:** The user receives a push when something happens (deposit landed, payment status, verification result) and tapping it opens the right screen.
- **Where:** Any screen, then the matching target: Transaction detail, KYC, Notifications.
- **Why:** The phone registers for pushes after sign in and unregisters on sign out, but nothing sends yet. A tap opens the notifications list because the app is not told where to go.
- **How it's used and what it touches:** Connects with A5, A24, A39.
- **Preferred delivery:** Each push says which screen it opens and which item it is about. Sign out stops pushes to that phone.

### A26. Saved bank accounts  ·  Priority: High  ·  Both  ·  Refs: S104, S91, E2
- **What we want:** The user can see, add and delete saved bank accounts for withdrawals, and pick from the banks supported in their country. Adding a bank account asks for the PIN when the rules say so.
- **Where:** Account > Bank accounts, Wallets > Withdraw > Select bank account > Add your bank account.
- **Why:** The list of banks has one source that crashes and another that works. There is nothing that saves a bank account or checks the PIN for it, so the app uses a mock.
- **How it's used and what it touches:** The user adds an account, sees the holder name (A27), and later picks it on Withdraw. Connects with A2, A6 and A27.
- **Preferred delivery:** The banks per country, display-ready and in display order, and the user's list with a stable id per item so a list can update in place.

### A27. Holder name check before saving or paying  ·  Priority: High  ·  Both  ·  Refs: S23, S65, S106
- **What we want:** When the user types a bank account, wallet, Alipay or WeChat ID, the app shows the registered holder name before they save or pay, and says whether it matches the name the user typed. A saved bank account for withdrawals should belong to the user, and the user should be told if it does not.
- **Where:** Account > Bank accounts > Add, Withdraw > Add your bank account, Send > Recipient details, Send > Review.
- **Why:** Today the app shows a looked up name for Nigerian bank accounts only, and does not compare it. Nothing says how a name that does not match is reported or refused.
- **How it's used and what it touches:** The name appears under the number so the user can confirm. A name not found shows a clear message. Connects with A7, A26, A15.
- **Preferred delivery:** The holder name and the match answer in one reply, fast enough to show while the user types. Name not found is a normal answer, not a crash.

### A28. Balance and limit checks on the review screen (unverified)  ·  Priority: High  ·  Both  ·  Refs: S67
- **What we want:** Before the user confirms a convert, withdrawal or payment, the server says if the balance covers it, the payout currency's decimals, and which proof the user needs to provide.
- **Where:** Convert, Withdraw > Amount, Send > Review.
- **Why:** The app checks the balance itself. This has not been checked against a funded account.
- **How it's used and what it touches:** The Continue button turns off with a reason when the balance is short. Connects with A6, A7, A8 and A16.
- **Preferred delivery:** Part of the same answer the review screen already shows, display-ready.

### A29. Safe retries for send and convert  ·  Priority: High  ·  Both  ·  Refs: S101, E18
- **What we want:** If the phone loses connection after the user taps confirm, a retry must never pay or convert twice, and the app must be able to find out what happened. Quotes should say when they end. Review should warn about a first payment to a person, a new recipient waiting period and a new device waiting period.
- **Where:** Send > Review, Convert > Review, and the screens that show the result.
- **Why:** The app sends a key with each request but the server ignores it today. On a weak connection a request could run twice.
- **How it's used and what it touches:** The user either sees the result or "we are checking". Notices appear on the review screen. Connects with A7, A8 and A15.
- **Preferred delivery:** The same action sent twice gives the same result. A way to ask what happened to an earlier attempt. Warnings as display-ready text.

### A30. Find another Zolan user  ·  Priority: High  ·  Both  ·  Refs: S7
- **What we want:** The user can find another Zolan user by name, username or email (or their Zolan email alias) to send money to them.
- **Where:** Send > Recipient.
- **Why:** The search exists but always comes back empty, so the app has no Zolan user search.
- **How it's used and what it touches:** The user types, sees matching people, and picks one. Connects with A7 and A31.
- **Preferred delivery:** Results as the user types, display-ready (name, handle, avatar if any), with a stable id per person.

### A31. Saved recipients  ·  Priority: High  ·  Both  ·  Refs: S105
- **What we want:** The user can list, add, edit and delete saved recipients for each route, each with the details that route needs.
- **Where:** Send > Recipient, Account > Beneficiaries.
- **Why:** The app uses a mock. Editing exists only for China payments, and the shape of the other recipients is not known.
- **How it's used and what it touches:** Picking a saved recipient fills the recipient form. Connects with A7 and A27.
- **Preferred delivery:** The list per route, display-ready and in display order, with a stable id per item so the list can update in place.

### A32. Rates with fees and open corridors  ·  Priority: High  ·  Both  ·  Refs: S60, S61, M6, E1
- **What we want:** The Rates screens show current rates, the fee for each pay currency, which corridors are open, how the money can be received (bank transfer, Alipay, WeChat Pay), and the Global, Africa and Asia grouping.
- **Where:** Rates, Rates calculator, Select their currency.
- **Why:** The fee schedule and the live flag are served by the mock. The Africa and Asia tabs have no source, some rates are weeks old and one rate source always crashes.
- **How it's used and what it touches:** The user enters an amount and sees fee, net and received amount. Connects with A7, A8, A22 and A49.
- **Preferred delivery:** Display-ready rates and fees formatted per currency, in the order the screen shows them, with the time the rate was taken.

### A33. Profile photo, address and next of kin  ·  Priority: High  ·  Personal  ·  Refs: S14, E13
- **What we want:** The user can choose a profile photo, and save and read their residential address and next of kin (name, relationship, phone, address). The app should know which profile fields can be edited.
- **Where:** Account > Personal details, Choose photo, Edit address, Edit next of kin.
- **Why:** The profile has no photo, address or next of kin. Other fields sent for edit are silently ignored, so the app cannot tell which can be changed.
- **How it's used and what it touches:** The saved values appear on Personal details. Connects with A18 and A53.
- **Preferred delivery:** All fields the Personal details screen shows in one response. A clear answer when a field cannot be changed.

### A34. Delete account  ·  Priority: High  ·  Both  ·  Refs: S4
- **What we want:** The user can delete their account, with the list of reasons to choose from. If money or pending payments remain, the user is told which and why.
- **Where:** Account > Delete account.
- **Why:** The screen exists but nothing deletes. Closing an account with money in it must be refused with a clear reason.
- **How it's used and what it touches:** The user picks a reason, enters the PIN and sees the result. Connects with A2 and A15.
- **Preferred delivery:** The list of reasons display-ready, and refusals with a short message and a code we can branch on.

### A35. Team members and roles  ·  Priority: High  ·  Business  ·  Refs: BZ4, BZ7
- **What we want:** A business can list, add, edit, block, unblock and remove team members, with a set of roles and what each role may do (view balance, view transactions, start transfers, approve transfers, add recipients, manage team members, assign roles). The signed in user's own permissions should be known so the app can hide what they may not do.
- **Where:** Account (Business) > Team > Add team member.
- **Why:** The team screens run on a mock. Without the signed in user's permissions the app cannot hide buttons.
- **How it's used and what it touches:** The owner manages people, and each person sees only their allowed actions. Connects with A55, A16 and A38.
- **Preferred delivery:** The members and roles in display order with a stable id per member. The user's own permissions in the same answer the app reads at start.

### A36. Business name and verification status on Home  ·  Priority: High  ·  Business  ·  Refs: BZ20
- **What we want:** Business Home shows the business name in the greeting and the real verification status on the verify card.
- **Where:** Business Home.
- **Why:** The app takes the name from the business form and the status from a local state.
- **How it's used and what it touches:** Greeting and verify card. Connects with A9 and A39.
- **Preferred delivery:** In the same answer the app reads at start, display-ready.

### A37. Business wallets and history kept separate  ·  Priority: High  ·  Business  ·  Refs: BZ40
- **What we want:** A business sees its own wallets and its own transaction history, not the personal ones.
- **Where:** Business Home, Wallets, Transactions, Send.
- **Why:** Nothing in the requests says which account is meant, so the app cannot tell them apart.
- **How it's used and what it touches:** Connects with A19, A23 and A36.
- **Preferred delivery:** The app tells the server which account is active, and every list is scoped to it.

### A38. Business forms: option lists and field errors  ·  Priority: High  ·  Business  ·  Refs: BZ2, BZ50, S75
- **What we want:** The option lists on the Business forms (company type, industry, annual turnover, source of income, monthly volume, payouts per month, address proof type, ID type, gender, document slots) and the owner rules (minimum and maximum age, ownership bounds) come from the server. Errors on the forms say which field and why.
- **Where:** Business onboarding sheets, Business information, Business address, Team > Add team member, KYB owners.
- **Why:** Lists and rules live in the app, so a change needs an app release. Field errors are local.
- **How it's used and what it touches:** Each sheet shows the options in order. Errors show under the field. Connects with A9 and A35.
- **Preferred delivery:** Display-ready option lists in display order. Errors that name the field, with a short message we show as-is.

### A39. Telling the phone when verification finishes  ·  Priority: High  ·  Business  ·  Refs: BZ5, BZ10
- **What we want:** The phone learns when business verification is done and the business bank account is created, or when it is rejected, with what to fix and how long it should take.
- **Where:** Verification completed, Account > Verification, Business Home.
- **Why:** The mock flips the state after a delay. Which step to fix and the estimated time are not served.
- **How it's used and what it touches:** Connects with A9, A25 and A36.
- **Preferred delivery:** A status that changes over time and reaches the phone without a refresh, plus a push. Display-ready reason and time.

## Normal

### A40. Countries, timings and upload rules  ·  Priority: Normal  ·  Both  ·  Refs: S71, S72
- **What we want:** Countries (name, dial code, flag, phone length and grouping, default country), the app timings (resend countdown, lock timeout, link pause, verification wait between checks) and upload rules (accepted file types, image size and quality) come from the server.
- **Where:** Sign up, Business details, Team, Lock, KYC and KYB uploads.
- **Why:** These are stored in the app and need a release to change.
- **How it's used and what it touches:** Connects with A4, A9 and A17.
- **Preferred delivery:** One small answer the app can read at start, display-ready.

### A41. Password and PIN rules, code length  ·  Priority: Normal  ·  Both  ·  Refs: S73, BZ31
- **What we want:** The rules for passwords and PINs (length, rejected patterns, different rules for Personal and Business) and the length of the codes the user types.
- **Where:** Sign up, Change PIN, Change password, Forgot password.
- **Why:** The app holds these rules itself.
- **How it's used and what it touches:** The screen shows the rules as the user types. Connects with A2 and A12.
- **Preferred delivery:** Rules as display-ready text plus enough for the screen to check as the user types.

### A42. Device safety signals  ·  Priority: Normal  ·  Both  ·  Refs: S98
- **What we want:** The app tells the server if the phone looks unsafe (rooted, debugger, tampered app, emulator), and the server may restrict money actions or end the session. A new device waits a cooling off period before it is trusted.
- **Where:** After sign in, Send, Convert, Withdraw.
- **Why:** The app collects the signals but has nowhere to send them.
- **How it's used and what it touches:** The user sees a notice that explains what is restricted and for how long. Connects with A16 and A29.
- **Preferred delivery:** A clear answer about what is allowed on this device and until when, display-ready.

### A43. First deposit free offer  ·  Priority: Normal  ·  Personal  ·  Refs: S37
- **What we want:** The app learns whether the user still has the "first deposit is free" offer.
- **Where:** Home > "The first deposit is free" sheet, Add money.
- **Why:** The app cannot know.
- **How it's used and what it touches:** Shows or hides the sheet and the fee. Connects with A5.
- **Preferred delivery:** A yes or no the Home screen can read with its other data.

### A44. Home promo banners  ·  Priority: Normal  ·  Both  ·  Refs: S110
- **What we want:** The banners on Home (title, picture, where a tap goes, whether it is active, order) come from the server.
- **Where:** Home banner.
- **Why:** The app hardcodes four banners (Africa, USD to China, India, stablecoin).
- **How it's used and what it touches:** The banner carousel. A tap opens the matching corridor or screen. Connects with A32.
- **Preferred delivery:** The banners in display order, with a stable id per banner.

### A45. Report a transaction  ·  Priority: Normal  ·  Both  ·  Refs: S111
- **What we want:** The user can report a problem with a transaction with a reason and note, and then follow the status of the report.
- **Where:** Transaction detail > Report.
- **Why:** The button only opens the support screen today.
- **How it's used and what it touches:** The user submits and later sees the report status. Connects with A23 and A46.
- **Preferred delivery:** A status that changes over time and reaches the phone without a refresh.

### A46. Receipt or proof of payment  ·  Priority: Normal  ·  Both  ·  Refs: S112
- **What we want:** For every transaction, an official receipt the user can share, with reference, fee, rate, recipient and time.
- **Where:** Transaction detail > Share receipt.
- **Why:** The app builds the shared text itself, which is not an official proof.
- **How it's used and what it touches:** Connects with A23 and A47.
- **Preferred delivery:** A ready-to-share file, or display-ready content to put in one.

### A47. Statement export  ·  Priority: Normal  ·  Both  ·  Refs: S3
- **What we want:** The user picks a date range and receives a statement file they can save and share.
- **Where:** Account > Statement.
- **Why:** The mock writes a stub file.
- **How it's used and what it touches:** Connects with A16 and A23.
- **Preferred delivery:** A finished file, with a clear message if the range is too large or empty.

### A48. Alipay and WeChat QR code reading  ·  Priority: Normal  ·  Personal  ·  Refs: S30
- **What we want:** When the user uploads a QR code on the recipient form, they get the account ID and holder name from it.
- **Where:** Send > Recipient details > Upload QR code.
- **Why:** The mock returns a sample.
- **How it's used and what it touches:** The form fills in. Connects with A7 and A27.
- **Preferred delivery:** The ID and name, display-ready, or a clear "could not read this code".

### A49. Corridor waitlist  ·  Priority: Normal  ·  Personal  ·  Refs: S62
- **What we want:** For a corridor that is not live, the user can tap "Notify me when it's live", and the app knows whether they already joined. The copy also asks what they would send, so the wait list may keep that answer.
- **Where:** Rates > Rates calculator.
- **Why:** Nothing remembers the sign up.
- **How it's used and what it touches:** The button changes to "You're on the list". Connects with A32 and A25.
- **Preferred delivery:** Whether the user already joined, with the rest of the corridor data.

### A50. Notification channels  ·  Priority: Normal  ·  Personal  ·  Refs: S22
- **What we want:** The user chooses where they get notices (email, SMS and email with a monthly charge, SMS), sees their masked contact details, and turns each on or off.
- **Where:** Account > Notifications.
- **Why:** The app has the screen, but nothing stores the choice.
- **How it's used and what it touches:** Connects with A24 and A25.
- **Preferred delivery:** Display-ready channels with masked contacts, and the new state after a change.

### A51. Rewards and referrals  ·  Priority: Normal  ·  Personal  ·  Refs: S12, S40
- **What we want:** The user has a referral code, a link to share, a list of referred sign ups with the reward each earned, and the highest reward shown on the hero.
- **Where:** Account > Rewards, Invite your friends.
- **Why:** Nothing in the backend provides any of it, so it is a mock.
- **How it's used and what it touches:** Connects with A24.
- **Preferred delivery:** Everything the Rewards screen shows in one response, display-ready, paged for the history.

### A52. Trusted devices  ·  Priority: Normal  ·  Both  ·  Refs: S1
- **What we want:** The user can see the devices that are signed in and remove one. There is no screen for this in the app right now (it was moved aside), so this only matters if the design brings it back.
- **Where:** Account > Security (not in the app today).
- **Why:** It is a security feature users expect.
- **How it's used and what it touches:** Connects with A14 and A42.
- **Preferred delivery:** The devices in display order with a stable id per device, and the current device marked.

### A53. Changing the address after verification (unverified)  ·  Priority: Normal  ·  Personal  ·  Refs: S80
- **What we want:** When a verified user changes their address, the server decides if level 2 goes back to review, and the new verification state comes back with the saved address.
- **Where:** Account > Personal details > Edit address, Account > Verification.
- **Why:** The app decides this locally. It has not been checked against a verified account.
- **How it's used and what it touches:** The app warns the user before saving. Connects with A18 and A33.
- **Preferred delivery:** The new verification state in the same answer as the saved address.

### A54. Changing one business detail after verification (unverified)  ·  Priority: Normal  ·  Business  ·  Refs: BZ35
- **What we want:** A business can change a single detail (for example industry) from Account without sending the whole profile again, and can edit the business address after verification where the rules allow.
- **Where:** Account > Business details > Edit industry, Edit address.
- **Why:** The mock allows it only while verification is open. It has not been checked on a verified business.
- **How it's used and what it touches:** Connects with A9 and A38.
- **Preferred delivery:** The saved detail and the verification state in one answer, with a clear message if it needs review.

### A55. Second person approves a payout  ·  Priority: Normal  ·  Business  ·  Refs: S10
- **What we want:** A payout started by one team member can wait for a second person to approve it.
- **Where:** Account (Business) > Team roles (Approve transfers), Send > Review.
- **Why:** The design lists "Approve transfers" as a permission, but the app has no approval step.
- **How it's used and what it touches:** The first person sees "waiting for approval", the approver gets it in a list. Connects with A35 and A25.
- **Preferred delivery:** A status that changes over time and reaches the phone without a refresh, and a push to the approver.

### A56. Sign up and sign in answers that do not leak  ·  Priority: Normal  ·  Both  ·  Refs: E14, E15, E16
- **What we want:** Signing in with a wrong email or wrong password should look the same, a phone number already used by another verified account should be refused at sign up, and a phone number that cannot receive texts should be caught before sending a code.
- **Where:** Login, Sign up > Phone, KYC phone code.
- **Why:** Today sign in tells an outsider if an email has an account. Many accounts can share a phone number. A code is reported sent to a number that cannot get it.
- **How it's used and what it touches:** Connects with A12 and A15.
- **Preferred delivery:** A neutral message for sign in, and a clear message on the phone field at sign up.

### A57. Checks on China sender details  ·  Priority: Normal  ·  Personal  ·  Refs: E4, E8
- **What we want:** The sender details for China payments are checked: an empty form is refused, and dates, countries and postcodes must be valid.
- **Where:** Send > China payout > Sender details.
- **Why:** Today almost anything is accepted, so a payment could fail later for a bad detail.
- **How it's used and what it touches:** Connects with A7 and A15.
- **Preferred delivery:** Errors that name the field with a short message we show under it.
