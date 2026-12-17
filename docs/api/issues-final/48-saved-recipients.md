---
kind: Ask
priority: high
side: both
area: send
sources: asks A31; gaps S105
---

# [Backend] Saved recipients

## Kind

Ask

## What we want

The user can list, add, edit and delete saved recipients for each route, each with the details that route needs.

## Where

Send > Recipient, Account > Beneficiaries.

## Why

List, add and delete of saved recipients exist, but the field list of each recipient is not known (issue 09). Edit exists only for China payments. The app uses a mock.

## How it's used and what it touches

Picking a saved recipient fills the recipient form. Connects with issue 08 and issue 44.

## Preferred delivery

The list per route, display-ready and in display order, with a stable id per item so the list can update in place.
