# [Backend] Business teams, roles and transfer approvals: planned? what shape?

- Kind: Question
- Labels: backend, question
- Gap ids: S9, S10
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a team for Business accounts: members, a role, permissions, and a second person who approves transfers. We found no endpoint for any of it. Is it planned, and what will it look like?

## Where

- Endpoint: none found
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Nothing. We read the 223 paths in the Swagger spec and found no team, member, role, permission or approval path. We looked at `GET /user/me` (#0183) and `POST /transfer` (#0116).

## What came back

Not applicable. The nearest things we found:

| Path | Why it is not this |
|---|---|
| `/kyc/tier-3/people` | Owners and directors for KYB, not app users who sign in |
| `/user/me` field `roles` | Only `["USER"]` (#0183) |
| `/risk-operations` | A fraud information request, not an approval |
| `POST /transfer`, `POST /china-payments/execute` | Execute at once. No pending or approved state. |

## What we expected

For the design below, route names and shapes, or a decision that it is not coming.

What the new design shows (Account (Business)):

- Empty state: "No teams", "You haven't added a team member"
- A member row (name and role "Admin"), and the screens "Team member" and "Edit team member" with a "Role" field
- Permissions, exactly as labelled:
  - View account balance
  - View transactions
  - Initiate transfers
  - Approve transfers
  - Add recipients
  - Manage team members
  - Assign roles
- Business intro slide: "Your team, your approvals"
- "Approve transfers" means one person starts a payout and another approves it.

The KYB owner step ("Who owns or controls this business?") shows the same permission checkboxes, except "View transactions". It is not clear if the owner list and the team are the same list.

## Why it matters for the app

Account (Business), Home (Business) and every payout. Workaround exists: hide the team screens and let one user do everything. But then "Your team, your approvals" on the intro would not be true.

## Proof

No call numbers. Call #0183 shows `roles`. Full requests and responses: docs/api/log/

## What we need from backend

1. Are teams, roles and approvals planned? If yes, when?
2. How does a team member sign in: do they get their own login under the business, or share one?
3. The endpoints to list, add, edit and remove a member, and to set a role. Which fields?
4. Are the seven permissions above the real list? Are they fixed per role (such as "Admin"), or set one by one? What other roles exist?
5. How does approval work: does `POST /transfer` create a pending transfer, who is told, and which call approves or rejects it? Does the transaction PIN belong to the starter, the approver, or both?
6. Are there limits (for example, approval only above an amount)?
7. Is a Business account a merchant, or a normal user (see draft 27)? This decides where the team lives.
