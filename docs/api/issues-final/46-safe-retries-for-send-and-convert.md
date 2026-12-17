---
kind: Ask
priority: high
side: both
area: send
sources: old drafts 25; asks A29; gaps S101, E18
---

# [Backend] Safe retries for send and convert

## Kind

Ask

## What we want

If the phone loses connection after the user taps confirm, a retry must never pay or convert twice, and the app must be able to find out what happened. Quotes should say when they end. Review should warn about a first payment to a person, a new recipient waiting period and a new device waiting period.

## Where

Send > Review, Convert > Review, and the screens that show the result.

## Why

The app sends an idempotency key with each request but the server ignores it: the same create sent twice with one key made two rows (#0297, #0298, E18). On a weak connection a request could run twice. The quote carries `expiresAt`, but the preview notices are missing.

## How it's used and what it touches

The user either sees the result or "we are checking". Notices appear on the review screen. Connects with issue 08, issue 10 and issue 32.

## Preferred delivery

The same action sent twice gives the same result. A way to ask what happened to an earlier attempt. Warnings as display-ready text.

## Evidence

Calls #0297 to #0300. Both creates answered 201 with different ids and we removed both rows (#0299, #0300).

## Open questions

1. Do the transfer, convert and China execute calls protect against a repeated request today, and how (a header, a single-use `quoteId`, something else)?
2. If a header, what is it called and how long is a key remembered?
3. What does the server answer on the repeat: the first result again, or an error?
4. What does the server return for an expired quote (status and code)?
