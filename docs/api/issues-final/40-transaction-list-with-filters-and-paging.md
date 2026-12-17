---
kind: Ask
priority: high
side: both
area: wallets
sources: old drafts 46; asks A23; gaps S38, S113, M4, E3
---

# [Backend] Transaction list with filters and paging

## Kind

Ask

## What we want

The list of transactions loads as the user scrolls, newest first, and filters by currency, type, status and date. The filter sheet shows only options that exist.

## Where

Home > Transactions, Filters sheet.

## Why

The app fetches the latest 200 and filters on the phone. Some filters crash on the server (issue 12) and the date filter has no known name. We have never seen a transaction item, because every list we fetched is empty (#0027, #0029, #0051).

## How it's used and what it touches

Pull to refresh, scroll to load more, tap a row to open Transaction detail (issue 62, issue 63). Connects with issue 06 and issue 64.

## Preferred delivery

Paged so the list loads as the user scrolls, newest first, stable order. A stable id per item so a list can update in place. A bad filter gives a clear error, not a crash.

## Open questions

1. Please send the field list, or one real example, for each kind of transaction.
2. Is there a single transaction detail call, or must the app call a path per kind? Which field in a list item says the kind and the id to use?
3. What are the allowed values of `type` and `status`, and what is the date filter called?

## Related

Issue 12 (500 on some filters).
