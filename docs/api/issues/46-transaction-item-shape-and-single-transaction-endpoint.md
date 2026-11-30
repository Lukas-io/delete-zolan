# [Backend] Transactions: what does an item look like, and is there one detail endpoint?

- Kind: Question
- Labels: backend, question
- Gap ids: M4 (list), none (detail)
- Status: draft (not filed)

## Kind

Question

## Summary

Every transactions list we have fetched is empty, because the test user has no tier and no money, so we have never seen an item. We also found no single endpoint that returns any transaction by id. Detail needs to know the kind first (transfer, conversion or China payment).

## Where

- Endpoint: `GET /api/v1/account/transactions`, `GET /api/v1/account/dashboard-summary`, `GET /api/v1/transfer/{transferId}`, `GET /api/v1/conversions/{id}`, `GET /api/v1/china-payments/{id}`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

List calls with and without filters (#0029, #0051). The dashboard also carries `recentTransactions` (#0027).

## What came back

`200` (#0029, #0051):

```json
{ "success": true, "message": "Success", "data": { "transactions": [], "nextCursor": null } }
```

The dashboard summary has `"recentTransactions": []` (#0027). The Swagger response is `data: {}`, so it does not describe an item either (see draft 21).

## What we expected

An example item for each kind (deposit, transfer, conversion, China payment), and the answers below. The design's list rows and Transaction Detail need: kind, direction, status, amounts and currencies on each side, fee, rate, counterparty name, reference, created time, and a receipt link.

## Why it matters for the app

Transactions list, Home recent, wallet lists, Transaction Detail, Filters. Blocks the flow: we cannot build the row or the detail view from guesses, and the app pages by offset while the server pages by cursor (see draft 03).

## Proof

Calls #0027, #0029, #0051. The detail paths come from the spec only and were never called.

Full requests and responses: docs/api/log/

## What we need from backend

1. The field list, or one real example response for each kind of transaction.
2. An answer: is there a single `GET /account/transactions/{id}`, or must the app call the kind specific path? If the latter, which field in the list item says the kind and the id to use?
3. The value lists for `type` and `status` (draft 03).
4. The name of a date filter.
