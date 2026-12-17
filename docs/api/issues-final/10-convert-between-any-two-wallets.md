---
kind: Ask
priority: blocking
side: both
area: rates
sources: old drafts 19; asks A8; gaps M1, E5
---

# [Backend] Convert between any two wallets

## Kind

Ask

## What we want

The user can convert between any two wallets they hold, not only naira and yuan. The estimate and the final quote should agree.

## Where

Wallets > Convert > Success.

## Why

The app lets the user pick any pair. The server converts only NGN to CNY and CNY to NGN. Every dollar pair answers 400 "Unsupported currency pair." (#0064 to #0069, M1). The estimate and the quote also show different rates for the same pair (issue 14).

## How it's used and what it touches

The screen shows the rate, fee and the amount received, with a countdown until the quote ends. Connects with issue 03, issue 45 and issue 46.

## Preferred delivery

A quote with display-ready amounts and rate, and a clear expiry time. The same numbers on the estimate and on the quote.

## Evidence

Calls #0027, #0028, #0032, #0064 to #0069, #0117 to #0119.

## Open questions

1. Which conversion pairs will be supported, now and later? Is USD to anything planned?
2. Is CNY meant to be a wallet currency, or only a payout target? (See issue 36.)

## Related

USDT and USDC wallets are in issue 37. The PIN on convert is in issue 03.
