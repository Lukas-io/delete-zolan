# [Backend] Missing endpoints? Devices, notifications, statements, delete, push

- Kind: Question
- Labels: backend, question
- Gap ids: S1, S2, S3, S4, Q10, Q11
- Status: draft (not filed)

## Kind

Question

## Summary

The app has screens for trusted devices, a notifications list, statement export and account deletion, and it needs a way to learn about new money in. We found no endpoint for any of them. We need to know if they are planned, named differently, or not coming.

## Where

- Endpoint: none found
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: not applicable

## What we sent

Nothing. We read the Swagger endpoint list and called the endpoints it names that we could reach. The only session related calls we found are `POST /auth/logout`, `POST /auth/logout-all` and `PATCH /user/security/two-factor`.

## What came back

Not applicable. No call was made, because no matching endpoint exists in the list.

## What we expected

For each item below, a route name (or a decision that it is not coming).

| App screen | What it does |
|---|---|
| Trusted devices | List devices that are signed in, revoke one |
| Notifications | List of notifications, unread count |
| Statement export | Download a statement for a date range |
| Delete account | The user asks to close the account |
| Push or live updates | Learn that money arrived or a transfer finished |

## Why it matters for the app

Settings, Security, Notifications, Statements and Delete account. Workaround exists for each screen: hide it, or show it as "coming soon". Without push or live updates the app has to poll lists, which is slower and uses more data.

## Proof

No call numbers. The endpoint list is in docs/api/ENDPOINTS.md (built from real calls) and the Swagger page.

Full requests and responses: docs/api/log/

## What we need from backend

1. Trusted devices: is there a list and revoke endpoint? If not, is it planned?
2. Notifications: a list endpoint and an unread count, or a decision that the app builds this from transactions.
3. Statement export: an endpoint, and the file format (PDF, CSV).
4. Delete account: an endpoint, and what the server does with money and records.
5. Push: should the app register a device token (which call), or poll? Is there a webhook or socket path for the phone?
