# Zolan API exploration

We walk the backend by hand before wiring it into the app, so the app is built on what the server really does, not on the Swagger page (which documents every response as an empty `data: {}`).

| File | What it holds |
|---|---|
| [PERSONA.md](PERSONA.md) | The test customer every call is made as |
| [FLOW.md](FLOW.md) | The flow map: each app screen, the endpoints it calls, in order |
| [ENDPOINTS.md](ENDPOINTS.md) | Field level reference for each endpoint, built from real calls |
| [GAPS.md](GAPS.md) | Where the backend and the screens do not line up |
| [QUESTIONS.md](QUESTIONS.md) | Open questions for the backend developer |
| [log/](log/) | Every call ever made: one readable file per day, plus `calls.jsonl` with full bodies, plus `emails.md` with every email the server sent |

## Making a call

Every call goes through `tool/api/zcall.py`, which sends it and writes it to the log. Nothing is called any other way, so the log is the complete history.

```sh
python3 tool/api/zcall.py GET /account/balances --auth --flow wallets --note "Balances right after sign up"
python3 tool/api/zcall.py POST /auth/verify --json '{"email":"{{email}}","password":"{{password}}"}' --flow login
```

- `--auth` sends the saved access token.
- `--flow` and `--note` say which flow the call belongs to and why it was made.
- `--keep name=data.some.field` saves a value from the response for later calls, used as `{{name}}`.
- Tokens in a response are saved automatically.

Passwords, PINs, tokens and ID numbers are replaced with `[redacted]` in the log. The real values live only in `docs/api/.session.json`, which is not committed.

## Rules

- One persona at a time, written down in PERSONA.md before its first call.
- Think before any call that cannot be undone (moving money, submitting KYC), and note the reasoning in `--note`.
- A finding goes into FLOW.md or GAPS.md with the call number that proves it.
