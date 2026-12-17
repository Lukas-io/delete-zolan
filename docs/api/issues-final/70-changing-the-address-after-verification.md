---
kind: Ask
priority: normal
side: personal
area: account
sources: asks A53; gaps S80
verified: no
---

# [Backend] Changing the address after verification

Unverified: this could not be fully checked against the live server (it needs a funded or tier 2 test user, or a real request body).

## Kind

Ask

## What we want

When a verified user changes their address, the server decides if level 2 goes back to review, and the new verification state comes back with the saved address.

## Where

Account > Personal details > Edit address, Account > Verification.

## Why

The app decides this locally. It has not been checked against a verified account.

## How it's used and what it touches

The app warns the user before saving. Connects with issue 35 and issue 50.

## Preferred delivery

The new verification state in the same answer as the saved address.
