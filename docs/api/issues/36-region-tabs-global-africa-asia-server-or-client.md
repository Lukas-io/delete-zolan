# [Backend] Region tabs (Global, Africa, Asia) on rates and the currency picker: server or client?

- Kind: Question
- Labels: backend, question
- Gap ids: M6
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) groups rates and the "Select their currency" picker into tabs. `GET /transfer/rates` and `GET /transfer/supported-countries` have no region field. Is there a server field we missed, or should the app group countries itself?

## Where

- Endpoint: `GET /api/v1/transfer/rates`, `GET /api/v1/transfer/supported-countries`, `GET /api/v1/transfer/supported-currencies`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

```http
GET /api/v1/transfer/rates
GET /api/v1/transfer/supported-countries
```

## What came back

`200` (#0031, #0034). `/transfer/rates` returns 132 pairs, all against USD, and some are about six weeks old. `/transfer/supported-countries` lists countries. Neither has a region, continent or group field. `GET /transfer/supported-currencies` (#0033) lists 241 currencies, including crypto codes, with no popular flag.

## What we expected

Either a region field on each country or currency, or confirmation that the app builds the groups.

What the new design shows:

- Rates: tabs "Global", "Africa", "Asia"
- "Select their currency": "Popular Currency", "Stablecoin", "Global", "Asia", "Africa", and a search with "Result"
- "Payouts to Kenya are coming soon": we assume this is a flag, but we found none in any endpoint.

## Why it matters for the app

Rates and Payout, Select their currency. Workaround exists: the app keeps its own country-to-region list. The risk is that it drifts from what the server supports, and the server's "coming soon" countries cannot be shown.

## Proof

Calls #0031, #0033, #0034. Full requests and responses: docs/api/log/

## What we need from backend

1. Is there a region (or continent) field on rates, countries or currencies? If not, is the app expected to group them itself?
2. Is there a "popular" or "recent" list from the server, or is that also the app's?
3. Is there a field for a country that is listed but not live yet ("coming soon")?
4. Are the rates meant to be that old (about six weeks for some pairs)? How often do they refresh?
5. The stablecoin group in the picker needs stablecoin currencies and networks (see draft 19).
