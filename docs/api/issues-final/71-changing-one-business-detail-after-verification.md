---
kind: Ask
priority: normal
side: business
area: business
sources: asks A54; gaps BZ35
verified: no
---

# [Backend] Changing one business detail after verification

Unverified: this could not be fully checked against the live server (it needs a funded or tier 2 test user, or a real request body).

## Kind

Ask

## What we want

A business can change a single detail (for example industry) from Account without sending the whole profile again, and can edit the business address after verification where the rules allow.

## Where

Account > Business details > Edit industry, Edit address.

## Why

The mock allows it only while verification is open. It has not been checked on a verified business.

## How it's used and what it touches

Connects with issue 11 and issue 55.

## Preferred delivery

The saved detail and the verification state in one answer, with a clear message if it needs review.
