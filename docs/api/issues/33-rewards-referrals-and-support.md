# [Backend] Rewards, referrals and support: planned? what shape?

- Kind: Question
- Labels: backend, question
- Gap ids: S12, S13
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a Rewards entry on Home, a referrals screen, and a Support screen. We found no endpoint for any of the three. Are they planned, and what will they look like?

## Where

- Endpoint: none found
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Nothing. We read the 223 paths in the Swagger spec and found no path with referral, reward or support in its name. Register takes no referral field (#0013).

## What came back

Not applicable. `referralSource` on onboarding is "how did you hear about Zolan" (free text), not a referral code.

## What we expected

For each item, a route name (or a decision that it is not coming).

| Design item | Design label | What the app would need |
|---|---|---|
| Rewards | "Rewards" (icon in the Home header, both Personal and Business) | What a reward is (points, cash, a badge), a list, and how it is claimed |
| Referrals | "REFERRED SIGNUPS", "No referrals", "Invite your friends" | The user's referral code or link, a list of people who signed up, and the status of each |
| Support | the Support screen | A way to reach support: a chat, a ticket, or just a link or email |

## Why it matters for the app

Home header, Rewards, Invite your friends, Support. Workaround exists for each: hide it, or show it as "coming soon". Referrals also needs a way to credit a signup, so the register call may need a referral code field.

## Proof

No call numbers. Call #0013 shows the register fields. Full requests and responses: docs/api/log/

## What we need from backend

1. Rewards: is it planned? What does a user earn, and how does the app read and claim it?
2. Referrals: where does the app get the user's code or link? Does register or onboarding take a referral code, and which field?
3. Referrals list: which fields per person (name, date, status)? What counts as a successful referral, and does it pay out?
4. Support: is there an endpoint (create a ticket, list tickets, chat token), or is it only an email, phone or chat link the app opens?
