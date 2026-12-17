---
kind: Ask
priority: high
side: both
area: send
sources: old drafts 26; asks A30; gaps S7
---

# [Backend] Find another Zolan user

## Kind

Ask

## What we want

The user can find another Zolan user by name, username or email (or their Zolan email alias) to send money to them.

## Where

Send > Recipient.

## Why

The search call exists but always comes back empty for an exact username, an email, the `@zolan.com` alias and a first name (#0100, #0101, #0103, #0275 to #0278). The test account exists and has finished onboarding.

## How it's used and what it touches

The user types, sees matching people, and picks one. Connects with issue 08 and issue 48.

## Preferred delivery

Results as the user types, display-ready (name, handle, avatar if any), with a stable id per person.

## Evidence

Calls #0100, #0101, #0103, #0275 to #0278.

## Open questions

1. Which fields does `q` match, exact or partial?
2. Which users can be found (only verified ones)?
3. What does one result look like?
