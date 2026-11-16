# Questions for the backend developer

Short list, most blocking first. Each one names the call that raised it (see [log/](log/)). Answers get written back here, then moved into FLOW.md or GAPS.md.

## Blocking the walk

| # | Question | Why it matters | Raised by |
|---|---|---|---|
| Q1 | Can you approve tier 1 KYC for our test user from the admin side on staging? User id `cmwixuhfm00020xpk5ocdmwmq`, email `adaimports1116@fldubai.com`. | The test user is a made-up person, so she cannot pass a real identity check. Without a tier she has no accounts and cannot move money, so we cannot see those flows. | #0023, #0024 |
| Q2 | Once she has an NGN account, can you credit it on staging (any amount, for example NGN 500,000)? Or tell us how to fund it without real money. | Convert, send and China payments all need a balance. | #0027 |
| Q3 | Do text message codes really send on staging? Is there a fixed test code? | Her phone number cannot receive texts. | |

## Shaping the app

| # | Question | Raised by |
|---|---|---|
| Q4 | Register needs `businessName`. Is Zolan business only, or should a personal account be possible without one? | #0014 |
| Q5 | Register takes email, names, phone and password in one call, then emails the code. Is there a way to verify the email before collecting the rest? Our screens do it in that order. | #0017 |
| Q6 | `complete-onboarding` needs `country`, `referralSource` and `primaryInterests`. What format should `country` be (ISO code like `NG`, or the name)? Is there a fixed list for `referralSource`? | #0035, #0037 |
| Q7 | New users have `emailTwoFactorEnabled: true`. Does every login ask for an emailed code? Can a trusted phone skip it? | #0019 |
| Q8 | How long do the access token and the refresh token live? Does refresh give a new refresh token each time? | #0018 |
| Q9 | Is there a list of error codes? Validation errors carry `errors: [{ field, message }]` but no `code`. Which errors do carry one (expired session, suspended account, wrong PIN, PIN locked)? | #0005 |
| Q10 | The app has screens for trusted devices, a notifications list, statement export, account deletion, and USDT and USDC wallets. We found no endpoints for these. Planned, named differently, or not coming? | endpoint list |
| Q11 | Is there a push notification or webhook path for the phone (new money in, transfer done), or should the app poll? | endpoint list |
