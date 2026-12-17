---
kind: Ask
priority: high
side: both
area: send
sources: asks A27; gaps S23, S65, S106
---

# [Backend] Holder name check before saving or paying

## Kind

Ask

## What we want

When the user types a bank account, wallet, Alipay or WeChat ID, the app shows the registered holder name before they save or pay, and says whether it matches the name the user typed. A saved bank account for withdrawals should belong to the user, and the user should be told if it does not.

## Where

Account > Bank accounts > Add, Withdraw > Add your bank account, Send > Recipient details, Send > Review.

## Why

Today the app shows a looked up holder name for Nigerian bank accounts only (the name lookup works for NG bank accounts, #0135) and does not compare it. We have not seen a proven success shape. There is nothing for wallet, Alipay or WeChat ids, and nothing says how a name that does not match is reported or refused.

## How it's used and what it touches

The name appears under the number so the user can confirm. A name not found shows a clear message. Connects with issue 08, issue 43, issue 32.

## Preferred delivery

The holder name and the match answer in one reply, fast enough to show while the user types. Name not found is a normal answer, not a crash.
