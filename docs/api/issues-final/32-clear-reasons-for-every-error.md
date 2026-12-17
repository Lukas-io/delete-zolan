---
kind: Ask
priority: high
side: both
area: auth
sources: old drafts 08; asks A15; gaps S94, E10, E17
---

# [Backend] Clear reasons for every error

## Kind

Ask

## What we want

Every error the app has to react to says why in a way we can act on, not only in a sentence.

## Where

Everywhere. Examples: session expired, account suspended, wrong or locked PIN, extra check needed, too many tries (and when to retry), limit reached, new recipient or new device waiting period, device restricted, channel switched off, update required, maintenance, quote expired, repeated request, name not found, account still has balance, account still has pending payments.

## Why

Only two errors carry a code today: `KYC_TIER_REQUIRED` and `EMAIL_ALREADY_EXISTS` (#0168, #0262). Every other error has a sentence only, so the app would have to match on wording (E10). A broken request also answers as a server crash (issue 23). Related answers are in issue 21 (wrong PIN is 409), issue 15 (every dead refresh token says reuse detected) and issue 22 (errors that are not JSON).

## How it's used and what it touches

The app shows the message as-is and decides what to do next by the code (sign in again, show a notice, offer retry). Connects with almost every ask.

## Preferred delivery

Errors carrying a short message we can show as-is and a code we can branch on. Field errors say which field. Same shape in every flow. Please also send the full list of codes with the status each one returns.

## Evidence

Calls #0155, #0160, #0167, #0168, #0179, #0180, #0192, #0197, #0210, #0235, #0240, #0245, #0260, #0262, #0263. Examples without a code: wrong current PIN 409 (#0192), wrong current password 401 (#0197), expired token 401 "Invalid or expired token" (#0160), token after logout 401 "Token has been revoked" (#0235), wrong login code 400 (#0180), unknown email on login 404 (#0260).
