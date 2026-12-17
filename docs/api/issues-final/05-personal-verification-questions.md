---
kind: Ask
priority: blocking
side: personal
area: kyc
sources: old drafts 20, 30; asks A4; gaps S8, S20, F8
---

# [Backend] Personal verification questions

## Kind

Ask

## What we want

The server defines and accepts the personal verification questions: employment status, monthly income, source of funds, source of wealth, years earning, intended use, expected monthly volume, average amount, frequency, who the user transacts for, usual recipients and main transfer purpose. It also confirms the phone number with a text code during verification.

## Where

Home > Verify card > KYC form pages, and the phone code step.

## Why

No part of the server names these questions today. A free `data` object on the draft call might hold them, but nothing says so (#0174, #0175). The page order, fields and option lists live in the app, so any change needs an app release.

## How it's used and what it touches

The app draws each page from what the server says, saves progress as the user goes, and submits at the end. Connects with issue 01, issue 35 and issue 57.

## Preferred delivery

The whole form (pages, order, questions, answer options and which pages depend on earlier answers) in one response, in display order, with display-ready labels. Progress saved so the user can leave and come back. Field errors carry a short message we show under the field.

## Evidence

Calls #0145, #0170, #0171, #0174, #0175.

## Open questions

1. Is this form required, and for which tier (1, 2 or later)?
2. Where do the answers go, and what are the keys, types and allowed values for each question?
3. What is `currentStep` (a number from where to where)?
4. Which call ties an uploaded source-of-funds document to this user's KYC? (`POST /uploads/signature` gives a signed upload, #0145.)
5. Is the phone code step required for tier 1, tier 2, or only inside the business form?
6. Does anything else need the user to confirm the answers (a submit call)?

## Related

Issue 25 (phone code reported sent to a number that cannot get texts).
