---
kind: Ask
priority: blocking
side: both
area: auth
sources: old drafts 37; asks A2; gaps S95, S70, S91, M2, M7, E6, E9
---

# [Backend] Transaction PIN checked by the server

## Kind

Ask

## What we want

The server decides whether a PIN is right, counts wrong tries, and locks the user out after too many. It should also say, for each money action, whether a PIN is needed.

## Where

Sign up > Create PIN, Account > Security > Change PIN, the PIN step in Send, Convert and Withdraw, Account > Bank accounts > Add bank account, and the Lock screen.

## Why

The app counts attempts itself (limit 5) and decides alone when to ask for a PIN. The calls to set, change and read the status of the PIN exist. There is no verify-only call, no attempt count kept by the server and no locked answer. The design asks for a PIN on convert and on China payouts, but the convert and China execute calls list no PIN field (#0116 to #0119, #0124, #0132 to #0134, M2, M7).

## How it's used and what it touches

Each PIN sheet sends the PIN with the action it protects. A locked PIN ends the session and sends the user to sign in. Connects with issue 08, issue 10, issue 43, issue 32 and issue 58 (PIN rules).

## Preferred delivery

A way to check a PIN on its own, a remaining tries count we can show, and a clear locked answer. One consistent wrong-credential answer for all PIN screens.

## Evidence

Calls #0116 to #0119, #0124, #0132 to #0134.

## Open questions

1. Does the China payment execute call need the PIN? If yes, which field name?
2. Does the convert call need the PIN?
3. Which other money actions need the PIN (add money, withdraw, beneficiary changes, add bank account)?
4. Is the PIN meant to be checked on its own before a money step?

## Related

Issue 20 (PIN length check on transfer) and issue 21 (wrong current PIN answers 409).
