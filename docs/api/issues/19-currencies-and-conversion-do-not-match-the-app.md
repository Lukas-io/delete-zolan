# [Backend] Currencies: API has NGN, USD, CNY only, app has USDT and USDC

- Kind: Gap
- Labels: backend, enhancement
- Gap ids: S5, M1, M2, F4
- Status: draft (not filed)

## Kind

Gap

## Summary

Accounts, balances and conversions in the API use NGN, USD and CNY, and only NGN to CNY and CNY to NGN convert. The app shows USDT and USDC wallets, no CNY, converts between any two wallets, and asks for a PIN on convert, which the convert call does not take. Product needs backend input before it decides.

## Where

- Endpoint: `GET /api/v1/conversions/rate`, `GET /conversions/quote`, `POST /api/v1/conversions`, `GET /account/portfolio-balance`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

```http
GET /api/v1/conversions/rate?from=NGN&to=USD
Authorization: Bearer [redacted]
```

## What came back

`400` (#0064):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "", "message": "Unsupported currency pair." } ] }
```

| Call | Request | Result |
|---|---|---|
| #0065, #0068, #0069 | rate for `USD` to `NGN`, `USD` to `CNY`, `CNY` to `USD` | 400 `Unsupported currency pair.` |
| #0066, #0067 | rate for `NGN` to `CNY`, `CNY` to `NGN` | 200 (`supportedPairs`: `NGN_CNY`, `CNY_NGN`) |
| #0032, #0028 | `from`, `to` or `currency` missing or outside the list | 400 `expected one of "NGN"\|"USD"\|"CNY"` |
| #0027 | dashboard summary | `portfolioTotals` for `NGN`, `USD`, `CNY` only |
| #0117 to #0119 | `POST /conversions` | needs `quoteId`, `fromAccountId`, `toAccountId`. A `transactionPin` or `pin` in the body is ignored. |

`USDT` and `USDC` do appear as currency codes in the transfer reference data (`GET /transfer/rates`, #0031, and `GET /transfer/supported-currencies`, #0033), but not in any account or conversion call.

## What we expected

Not decided. We need to know what the backend plans before we say what we expected.

## Why it matters for the app

Wallets, Convert, Home totals. What the app does today: it shows USDT and USDC wallets and no CNY wallet, lets the user convert between any wallets, and asks for the transaction PIN on the convert confirm step. Blocks the flow: the API cannot serve those wallets or pairs.

## Proof

Calls #0027, #0028, #0031 to #0033, #0064 to #0069, #0117 to #0119. Full requests and responses: docs/api/log/

## What we need from backend

1. Will USDT and USDC wallets exist? If yes, when, and under which currency codes?
2. Is CNY meant to be a wallet currency, or only a payout target?
3. Which conversion pairs will the API support, now and later? Is USD to anything planned?
4. Should the app ask for the transaction PIN on convert? Today the server does not check one. If it should, which field carries it?
