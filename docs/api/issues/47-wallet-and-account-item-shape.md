# [Backend] Wallets: what does an account item look like?

- Kind: Question
- Labels: backend, question
- Gap ids: S6
- Status: draft (not filed)

## Kind

Question

## Summary

The test user has no wallet, so every account list is empty and we have never seen an account item. We cannot map the wallet cards, the wallet detail or the account details screen. Please send an example response from an account that has one.

## Where

- Endpoint: `GET /api/v1/account`, `GET /api/v1/account/balances`, `GET /api/v1/account/dashboard-summary`, `POST /api/v1/account/provision`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

The three read calls on a user with no tier and no account (#0021, #0022, #0027). Requesting an account needs tier 1 (#0168, see draft 43).

## What came back

`GET /account` (#0021) and `GET /account/balances` (#0022):

```json
{ "success": true, "message": "Success", "data": { "accounts": [], "pending": [] } }
```

```json
{ "success": true, "message": "Success", "data": { "accounts": [] } }
```

The dashboard summary has `"accounts": []` and `"virtualAccount": null` (#0027). Only `portfolioTotals` has values, and all are zero.

## What we expected

One real example for each of: a naira account, a USD account, a CNY account, a pending account (the `pending` list), and the virtual account object. The design needs: id, currency, balance, available balance, account number, bank name, account name, status, created time.

## Why it matters for the app

Home wallets, wallet detail, Add money (account details), Convert, Send. Blocks the flow: nothing after tier 1 can be mapped.

## Proof

Calls #0021, #0022, #0027, #0168.

Full requests and responses: docs/api/log/

## What we need from backend

1. The field list or an example response for each account kind.
2. An answer: what is in `pending`, and when does an account leave it?
3. An answer: does a new user get any wallet by default (draft 19)?
