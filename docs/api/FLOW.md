# Flow map

Each app screen, the endpoints it calls, and the order. A row is only filled in once a logged call proves it. Call numbers refer to [log/](log/).

## Basics (proven)

| Fact | Proof |
|---|---|
| Routes live under `/api/v1`; `/health` does not | #0001, #0002 |
| Success is `{ success: true, message, data }` | #0002 |
| A missing or bad token is `401 { success: false, message: "Unauthorized" }` | #0003 |
| A validation error is `400 { success: false, message: "Validation failed", errors: [{ field, message }] }` | #0005 |
| An unknown route answers with an HTML page, not JSON | #0004 |
| The server does not say which environment it is | #0001 |

## Auth

| App screen | Endpoint | Fields | Status |
|---|---|---|---|
| Create account | `POST /auth/register` | email, firstName, lastName, businessName, phoneNumber, password | fields proven (#0005), not yet called for real |
| Email code | `POST /auth/verify-email` | challengeId, email, code | fields proven (#0008) |
| Resend code | `POST /auth/resend-otp` | email, challengeId | fields proven (#0009) |
| Log in | `POST /auth/verify` | email, password | fields proven (#0006). This is the login call; there is no `/auth/login` |
| Login code | `POST /auth/verify-otp` | email, challengeId, code | fields proven (#0007) |
| Forgot password | `POST /auth/password-reset/request` | email | fields proven (#0010) |
| Token refresh | `POST /auth/refresh` | refreshToken | fields proven (#0011) |
| Finish onboarding | `POST /auth/complete-onboarding` | unknown, needs a token | #0012 |

## Not walked yet

Transaction PIN, profile, balances, account details, rates, convert, send, China payments, KYC.
