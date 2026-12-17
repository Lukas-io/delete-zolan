---
kind: Ask
priority: normal
side: business
area: business
sources: old drafts 28; asks A55; gaps S10
---

# [Backend] Second person approves a payout

## Kind

Ask

## What we want

A payout started by one team member can wait for a second person to approve it.

## Where

Account (Business) > Team roles (Approve transfers), Send > Review.

## Why

The design lists "Approve transfers" as a permission, but the app has no approval step.

## How it's used and what it touches

The first person sees "waiting for approval", the approver gets it in a list. Connects with issue 52 and issue 42.

## Preferred delivery

A status that changes over time and reaches the phone without a refresh, and a push to the approver.

## Open questions

1. Does the transfer call create a pending transfer when approval is needed? Which call approves or rejects it?
2. Does the transaction PIN belong to the starter, the approver, or both?
3. Are there limits (for example approval only above an amount)?

## Related

Issue 52 (team members and roles).
