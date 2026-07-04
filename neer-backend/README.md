# neer-backend

Go backend for the **নীড়** (Neer) Flutter fertility-care app.

> See the architecture plan: `/Users/bddacmac168/.claude/plans/i-want-to-build-robust-ullman.md`

## Quick start

```bash
# 1) Copy the dev env file
cp .env.example .env

# 2) Start Postgres + MinIO (Docker)
make dev

# 3) Run the API
make run

# 4) Smoke test
make health
make curl-doctors
make curl-anon
```

### Running without Docker

If the Docker daemon isn't available, point the API at any local Postgres 16/17.
Create a `neer` role + database, then export the DSN before `go run`:

```bash
createdb neer && psql -d neer -c "CREATE ROLE neer LOGIN PASSWORD 'neer' SUPERUSER;"
psql -U neer -d neer -f migrations/0001_schema.sql -f seed/9000_seed.sql

export DATABASE_URL="postgres://neer:neer@127.0.0.1:5432/neer?sslmode=disable"
export PASETO_SYMMETRIC_KEY="$(openssl rand -hex 32)"
go run ./cmd/api
```

> Object-storage features (report uploads) still need an S3-compatible endpoint;
> everything else (catalog, auth) works against Postgres alone.

## Layout

```
cmd/api/           HTTP + WebSocket server entrypoint
cmd/worker/        background jobs (reminders, webhook fan-out)
internal/
  auth/            anonymous accounts, PASETO tokens, partner-link
  catalog/         doctors, slots, packages, articles, clinics, tests
  journey/         per-user fertility-journey state
  booking/         consultations + test bookings
  chat/            care-coordinator chat hub (WebSocket)
  reports/         encrypted report uploads (presigned S3)
  prescription/    digital prescriptions
  payments/        bKash + Nagad webhook adapters
  notifications/   FCM / APNs fan-out
  partner/         couple-linking via invite codes
  db/              pgx pool, queries
  httpx/           middlewares (auth, recovery, request-id, CORS)
  config/          env-driven config loader
migrations/        *.sql, applied by Postgres on first start
seed/              development seed data (ported from Flutter mocks)
deploy/            docker-compose, Dockerfile, terraform
```

## Privacy model

Accounts are anonymous. A user is identified externally only by their
`নীড়-XXXXX` ID; we never store names or phone numbers in the clear.
Medical reports are **client-side encrypted** before upload — the server
sees ciphertext only.

## Endpoints (initial)

| Method | Path | Auth | Notes |
|---|---|---|---|
| POST   | `/v1/auth/anonymous`     | — | Create a fresh anonymous account, return tokens |
| POST   | `/v1/auth/refresh`       | refresh | Rotate the access + refresh token pair |
| GET    | `/v1/catalog/doctors`    | — | List BMDC-registered specialists |
| GET    | `/v1/catalog/slots`      | — | Today's available consultation slots |
| GET    | `/v1/catalog/packages`   | — | Subscription packages |
| GET    | `/v1/catalog/tests`      | — | Doctor-recommended diagnostic tests |
| GET    | `/v1/catalog/clinics`    | — | নীড়-verified referral clinics |
| GET    | `/v1/catalog/articles`   | — | Learn-library articles (list) |
| GET    | `/v1/catalog/articles/{id}` | — | Single article with body blocks |
| GET    | `/healthz`               | — | Liveness probe |

The rest of the surface (`/me/*`, bookings, chat, reports, prescription,
partner, webhooks) is tracked in the project plan and lands in follow-up
milestones.
