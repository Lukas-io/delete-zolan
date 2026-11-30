# [Backend] Withdraw to a bank account: which endpoints?

- Kind: Question
- Labels: backend, question
- Gap ids: S11
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a Withdraw flow that sends wallet money to the user's own bank account. No endpoint is named withdraw. The nearest are `POST /transfer/quote` and `POST /transfer`, whose bodies we could not work out (see draft 12). Is withdraw a normal transfer to a saved bank recipient, or something else?

## Where

- Endpoint: `POST /api/v1/transfer/recipients`, `POST /api/v1/transfer/quote`, `POST /api/v1/transfer`, `POST /api/v1/kora/banks/resolve`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Nothing that withdraws. The test user has no money and no KYC. We read the lists and probed the validators (#0078, #0080, #0091, #0104 to #0116, #0135, #0136).

## What came back

| Step | What we saw |
|---|---|
| Saved bank accounts | `GET /transfer/recipients` returns an empty list (#0078). The item shape is unknown. |
| Bank list | `GET /transfer/institutions` gave 169 banks for NG (#0080). `GET /paystack/banks` gave 280 (#0091). `GET /kora/banks` returns 500 (#0090, see draft 02). |
| Name check | `POST /kora/banks/resolve` needs `bank`, `account`, `currency: "NG"`. Only validation errors seen (#0135, #0136). |
| Save the account | `POST /transfer/recipients` rejected every `payeeType` we tried (#0105 to #0115). |
| Pay | `POST /transfer` takes `quoteId` and `transactionPin` (#0116, #0120). The quote body is unknown. |

## What we expected

A clear path for these design screens, using the design's labels: "Withdraw", "Select bank account" (with "No bank account" and "You haven't added a bank account"), "Add your bank account" with "Select bank", an amount step, and "Transfer successful! You have withdrawn".

## Why it matters for the app

Home (Personal) and Account, Bank accounts. Blocks the flow: no way to add a bank account or take money out.

## Proof

Calls #0078, #0080, #0090, #0091, #0104 to #0116, #0120, #0135, #0136. Full requests and responses: docs/api/log/

## What we need from backend

1. Is withdraw a normal `POST /transfer` to a saved recipient of type bank account? If not, what is the call?
2. The recipient body for a Nigerian bank account (see draft 12 for the same question), and which bank list to use (`/transfer/institutions`, `/paystack/banks` or `/kora/banks`).
3. Does the name check (`/kora/banks/resolve`) have to run before saving a recipient?
4. Which wallets can be withdrawn: NGN only, or USD and CNY too (to which countries)?
5. Fees, limits, and the KYC tier needed. Is the fee in the quote?
6. Is a withdraw instant, or does it have a pending state? Which field tells the app the final status?
