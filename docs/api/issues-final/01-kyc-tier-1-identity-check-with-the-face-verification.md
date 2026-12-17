---
kind: Ask
priority: blocking
side: personal
area: kyc
sources: old drafts 15, 20, 42; asks A3; gaps F7, E19, T2, T3
---

# [Backend] KYC tier 1: identity check with the face verification partner, result decided by the server

## Kind

Ask

## What we want

The user can complete the first level of identity verification inside the app: enter their ID number, agree to the consent, do the face check, and see the result. The result is decided by the server and reaches the phone without a refresh.

## Where

Home > Verify card > KYC > Level 1.

## Why

This step blocks every money flow. Without tier 1 a user has no accounts (#0167). The server side exists: start (needs `nin` and `consentGranted`), the widget details, then a completed call (F7). Opening the widget is app work and is not asked here. What is open on the server side: the completed call answered 200 and recorded `WidgetCompleted` for a session where the widget never ran (#0305, #0306, #0309). The tier was not granted, so nothing is bypassed. We do not know what moves a session from PROCESSING to verified (a Dojah webhook, a polling job, or staff). On staging the widget runs in Dojah test mode and needs a camera (T2, T3). See issue 02 for how to test.

## How it's used and what it touches

The app collects the ID number and consent, opens the partner's check, then waits for the real result. Passing unlocks issue 06, issue 07, issue 08 and issue 10. Connects with issue 33.

## Preferred delivery

The final result (passed, in review, failed with a reason, can retry) is decided by the server and reaches the phone without a manual refresh. Failure reasons are display-ready text.

## Evidence

Calls #0166 to #0168, #0173, #0254, #0255, #0305, #0306, #0309.

## Open questions

1. What confirms tier 1 after the completed call: a Dojah webhook, a polling job, or staff?
2. What are the final status values and the failure reasons?
3. Can Dojah collect the NIN inside the widget, or must the user type it first?

## Related

Old draft 43 (naira account BVN) is dropped: design v3 removed the BVN step and the server takes consent only.
