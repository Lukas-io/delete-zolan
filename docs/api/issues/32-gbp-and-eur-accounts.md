# [Backend] GBP and EUR accounts: are they coming?

- Kind: Question
- Labels: backend, question
- Gap ids: S15
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) lets the user request a GBP account and a EUR account. Every currency list in the API names NGN, USD and CNY only. Are GBP and EUR accounts planned, and how will the app request them?

## Where

- Endpoint: `POST /api/v1/account/provision`, `GET /api/v1/account`, `GET /api/v1/transfer/supported-currencies`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

`POST /account/provision` with an empty body, to read the required field (#0164). We did not get past KYC, so no account request succeeded for any currency.

```http
POST /api/v1/account/provision
```

```json
{}
```

## What came back

`400` (#0164): `currency` is required, a string. A request with a currency is refused with `403` until KYC is done (#0167, #0169). The currency lists (#0042, #0063) name NGN, USD and CNY only.

## What we expected

Either GBP and EUR accepted by `account/provision`, or a decision that they are not coming. The design screens: "Request for GBP account", "Request for EUR account", a success screen, and an account details screen for each. The Business intro slide also says "Get paid in USD, GBP, and EUR".

## Why it matters for the app

Home (Personal) and Home (Business), wallet cards for NGN, USD, GBP and EUR. Workaround exists: show only the currencies the server has. Then the design and the slide copy would promise more than the app does.

## Proof

Calls #0042, #0063, #0164, #0167, #0169. Full requests and responses: docs/api/log/

## What we need from backend

1. Does `POST /account/provision` accept `GBP` and `EUR`? If not, is it planned, and when?
2. The account details that come back for each: which fields (for example sort code, IBAN, account number, account name, bank name)?
3. The KYC tier needed. Is it the same as USD?
4. Are GBP and EUR for both Individual and Business, or Business only?
5. What can the user do with a GBP or EUR balance: add money, convert, send? Today only NGN and CNY convert (see GAPS M1) and the currency lists have no GBP or EUR (see draft 19).
