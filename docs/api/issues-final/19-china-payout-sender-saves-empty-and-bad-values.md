---
kind: Bug
priority: normal
side: personal
area: send
sources: old drafts 05; asks A57; gaps E4, E8
---

# [Backend] PUT /user/china-payout-sender saves empty and badly formatted values

## Kind

Bug

## Summary

`PUT /user/china-payout-sender` returns 200 and saves a row for an empty body, and accepts any text for dates, country, nationality and postcode. Only `idType` (`ID_CARD` or `PASSPORT`) is validated.

## Where

- Endpoint: `PUT /api/v1/user/china-payout-sender`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`)

## What we sent

Empty body (#0144):

```http
PUT /api/v1/user/china-payout-sender
Authorization: Bearer [redacted]
```

```json
{}
```

Badly formatted values (#0220):

```json
{ "birthDate": "12/04/1990", "nationality": "Nigeria", "countryCode": "NGA", "postcode": "" }
```

## What came back

#0144, `200`. Every field is `null` and a record now exists:

```json
{ "success": true, "message": "Sender details saved.", "data": { "id": "[id]", "userId": "cmwixuhfm00020xpk5ocdmwmq", "firstName": null, "lastName": null, "birthDate": null, "nationality": null, "idType": null, "idNumber": null, "city": null, "state": null, "streetAddress": null, "postcode": null, "countryCode": null } }
```

#0220, `200`, all four values stored as sent (response trimmed to those fields):

```json
{ "success": true, "message": "Sender details saved.", "data": { "birthDate": "12/04/1990", "nationality": "Nigeria", "countryCode": "NGA", "postcode": "" } }
```

The save is a partial update: fields left out keep their old value (#0220 changed four fields and the rest stayed). A wrong `idType` is rejected (#0217).

## What we expected

A `400` for an empty body, for a date that is not in the agreed format, for a country or nationality that is not in the agreed code format, and for an empty `postcode`. The record is later used for China payments, so bad values will fail downstream, away from where they were entered.

## Why it matters for the app

China payment flow, sender details step. Workaround exists: the app validates every field itself, but it has to guess the formats. We used `YYYY-MM-DD` and two letter codes (`NG`) because those matched the rest of the API.

## Proof

Calls #0144, #0217, #0218, #0220, #0221.

Full requests and responses: docs/api/log/

## What we need from backend

1. Which fields are required, and the format of each: `birthDate`, `nationality`, `countryCode`, `postcode`, `idNumber`.
2. Validation that rejects an empty body and values outside those formats.
