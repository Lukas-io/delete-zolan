# [Backend] Identity checks: Dojah widget, phone code and business form

- Kind: Gap
- Labels: backend, enhancement
- Gap ids: F7, F8, F9
- Status: draft (not filed)

## Kind

Gap

## Summary

The API's identity verification is a Dojah widget flow, plus a phone code step and a long business form. The naira account request takes `consent: true` and tier 1. The app has a verification entry point but none of these steps, and asks for a BVN on the naira account screen. Product needs backend input before it decides.

## Where

- Endpoint: `POST /api/v1/kyc/tier-1/sessions`, `POST /api/v1/kyc/phone/otp`, `POST /api/v1/kyc/submit`, `POST /api/v1/paystack/virtual-account`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test users: `adaimports1116@fldubai.com` (id `cmwixuhfm00020xpk5ocdmwmq`), `zolantest1116b@fldubai.com` (id `cmwiz6no2000o0xpkk5jygyxa`)

## What we sent

Start tier 1 (#0254, second test user):

```http
POST /api/v1/kyc/tier-1/sessions
Authorization: Bearer [redacted]
```

```json
{ "nin": "[private]", "consentGranted": true }
```

## What came back

`201` (#0254, trimmed). We read this as: the phone opens Dojah's widget with these values and then tells the server it is done. We did not complete the widget.

```json
{ "success": true, "message": "Tier 1 verification session created.", "data": { "referenceId": "ZOLAN-T1-[id]", "provider": "DOJAH", "status": "CREATED", "widget": { "provider": "DOJAH", "type": "custom", "appId": "[id]", "publicKey": "test_pk_[...]", "widgetId": "[id]" } } }
```

| Call | What we saw |
|---|---|
| #0173 | Tier 1 start needs `nin` (string) and `consentGranted: true` |
| #0170, #0171 | `POST /kyc/phone/otp` needs `phone`. It answered success (see the phone code issue). |
| #0175 | `POST /kyc/submit` needs 25 fields: business name, trading name, RC number, TIN, business type, industry, monthly volume, source of funds, address, three document URLs, representatives, declarations. We do not know which tier it belongs to. |
| #0166 | `POST /paystack/virtual-account` `{}` asks only for `consent: true`. No BVN field was reported. |
| #0168 | With `consent: true` and no tier 1: `403`, `code: "KYC_TIER_REQUIRED"` |

## What we expected

Not decided. We need the intended order of steps and which are required for which tier.

## Why it matters for the app

Verify identity, Add money (naira account). What the app does today: it has a verification entry point with no NIN field, no consent step and no Dojah widget, and the naira account screen asks for a BVN. Blocks the flow: without tier 1 a user has no accounts (#0167).

## Proof

Calls #0166 to #0168, #0170, #0171, #0173, #0175, #0254, #0255. Full requests and responses: docs/api/log/

## What we need from backend

1. The full tier 1 sequence: start, widget, "completed" call (path and body), and the status values the app should poll.
2. Is the phone code step required for tier 1, for tier 2, or only inside the business form?
3. What is `POST /kyc/submit` for, and who has to fill it (every user, or businesses only)?
4. Does the naira account need a BVN anywhere? Where does the server get it, if it does?
5. Does tier 1 need the NIN typed by the user, or can Dojah collect it inside the widget?
