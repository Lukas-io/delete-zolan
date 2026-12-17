---
kind: Ask
priority: high
side: business
area: business
sources: old drafts 28; asks A35; gaps BZ4, BZ7
---

# [Backend] Team members and roles

## Kind

Ask

## What we want

A business can list, add, edit, block, unblock and remove team members, with a set of roles and what each role may do (view balance, view transactions, start transfers, approve transfers, add recipients, manage team members, assign roles). The signed in user's own permissions should be known so the app can hide what they may not do.

## Where

Account (Business) > Team > Add team member.

## Why

The team screens run on a mock. We found no team, member, role, permission or approval path in the spec. Without the signed in user's permissions the app cannot hide buttons.

## How it's used and what it touches

The owner manages people, and each person sees only their allowed actions. Connects with issue 72, issue 33 and issue 55.

## Preferred delivery

The members and roles in display order with a stable id per member. The user's own permissions in the same answer the app reads at start.

## Open questions

1. Is this planned, and when?
2. How does a team member sign in: their own login under the business, or a shared one?
3. Are the seven permissions the real list? Are they fixed per role (Admin) or set one by one? What other roles exist?
4. Is the KYB owner list the same as the team?

## Related

Issue 72 (a second person approves a payout) and issue 73 (what a Business account is).
