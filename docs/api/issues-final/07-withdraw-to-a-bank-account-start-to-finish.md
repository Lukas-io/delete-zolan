---
kind: Ask
priority: blocking
side: both
area: wallets
sources: old drafts 31; asks A6; gaps S11, S39
---

# [Backend] Withdraw to a bank account, start to finish

## Kind

Ask

## What we want

The user can withdraw from a wallet to a saved bank account, see the fee and arrival time first, confirm with a PIN, and see the result.

## Where

Wallets > Withdraw > Select bank account > Amount > Review > PIN > Success.

## Why

The screens exist and run on a mock. The real withdrawal could not be mapped, so no real money can move. The amount screen shows an arrival time from a local guess. The bank list works from `GET /paystack/banks` (#0091), so that part is not asked here.

## How it's used and what it touches

The amount screen shows fee and arrival time for the chosen currency, the review screen confirms, the success screen shows the outcome. Connects with issue 03, issue 43, issue 44, issue 45 and issue 46.

## Preferred delivery

Display-ready fee, arrival time and totals, formatted per currency. The outcome is a status that changes over time and reaches the phone without a refresh.

## Evidence

Calls #0078, #0080, #0090, #0091, #0104 to #0116, #0120, #0135, #0136.

## Open questions

1. Is withdraw a normal transfer to a saved bank recipient? If not, what is it?
2. Does the holder name check have to run before a recipient is saved?
3. Which wallets can be withdrawn: NGN only, or USD and CNY too (to which countries)?
4. What are the fees, limits and the KYC tier needed? Is the fee in the quote?
5. Is a withdraw instant, or does it have a pending state? Which field gives the final status?

## Related

Issue 09 (field list of the transfer quote and recipient calls).
