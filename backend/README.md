# নীড় (Neer) — Backend API

REST API for the নীড় fertility-care Flutter app, built with
[**Gin**](https://gin-gonic.com/en/) + [GORM](https://gorm.io) on **PostgreSQL**.
Phone/OTP authentication, per-user records, and a global content catalog.

## Architecture

Layered, so business logic is testable without a DB and API/storage evolve
independently:

```
main.go            wiring + graceful shutdown
internal/
  config/          env-driven config (fails fast on missing prod secrets)
  models/          GORM entities (persistence only)
  dto/             API request/response contract + model→DTO mappers
  store/           repository interfaces + GORM implementation
  service/         business logic (auth, OTP, catalog, records) + unit tests
  auth/            JWT issue/verify, OTP hashing, gin middleware + tests
  api/             gin handlers, router, error mapping (thin transport)
  database/        connect, migrate, seed global catalog
  seed/            catalog data + per-user provisioning templates
```

Request flow: **api → service → store**. Catalog is global; profile / reports /
prescription / chat are per-user, provisioned at first login.

## Requirements

- Go 1.24+
- PostgreSQL 14+ running locally

## Setup

```bash
# 1) Start PostgreSQL (Homebrew example)
brew services start postgresql@17

# 2) Create the database
createdb neer          # or: psql -c 'CREATE DATABASE neer;'

# 3) Configure (optional — defaults work for a local Postgres)
cp .env.example .env   # edit DATABASE_URL / PORT if needed

# 4) Run — auto-migrates the schema and seeds data on first launch
go mod tidy
go run .
```

Server listens on `:8080` (override with `PORT`). Data is seeded only into empty
tables, so restarts are safe and idempotent.

## API documentation (Swagger)

Interactive Swagger UI is served at:

```
http://localhost:8080/swagger/index.html
```

The raw OpenAPI spec is at `http://localhost:8080/swagger/doc.json`.

The docs are generated from the `// @...` annotations on the handlers into the
`docs/` package. After changing any annotation, regenerate them:

```bash
go install github.com/swaggo/swag/cmd/swag@latest   # once
swag init -g main.go --parseInternal --parseDependency -o docs
```

## Configuration

| Env var            | Default                                          | Purpose                                   |
| ------------------ | ------------------------------------------------ | ----------------------------------------- |
| `APP_ENV`          | `development`                                    | `production` enforces a strong JWT secret and hides dev OTP codes |
| `DATABASE_URL`     | `postgres://localhost:5432/neer?sslmode=disable` | PostgreSQL DSN                            |
| `PORT`             | `8080`                                           | HTTP listen port                          |
| `JWT_SECRET`       | `dev-secret-change-me` (dev only)                | HS256 signing secret — **required in prod** |
| `TOKEN_TTL`        | `720h`                                           | Access-token lifetime                     |
| `OTP_TTL`          | `5m`                                             | One-time-code lifetime                    |
| `OTP_MAX_ATTEMPTS` | `5`                                              | Failed verifications before lockout       |
| `OTP_RESEND_EVERY` | `60s`                                            | Cooldown between code requests            |
| `CORS_ORIGINS`     | `*`                                              | Comma-separated allowed origins (lock down in prod) |

## Authentication

Phone + OTP. No SMS gateway is configured, so in **development** the code is
returned in `devCode` and logged; in production it would be delivered by SMS and
never returned. Codes are stored hashed with an attempt cap and resend cooldown.

1. `POST /api/v1/auth/request-otp` `{ "phone": "+8801700000000" }` → `{ devCode }` (dev)
2. `POST /api/v1/auth/verify-otp` `{ "phone", "code" }` → `{ token, user }`
3. Send `Authorization: Bearer <token>` on all other endpoints.

## Endpoints

All under `/api/v1`. Everything requires a bearer token except `/health` and
`/auth/*`. Everything is `GET` except where noted.

| Method | Path               | Response                                                   |
| ------ | ------------------ | ---------------------------------------------------------- |
| GET    | `/health`          | `{ "status": "ok" }`                                       |
| POST   | `/auth/request-otp`| `{ message, devCode? }`                                    |
| POST   | `/auth/verify-otp` | `{ token, user }`                                          |
| GET    | `/auth/me`         | `{ id, phone }`                                            |
| GET    | `/doctors`         | `[Doctor]`                                                 |
| GET    | `/slots`           | `[TimeSlot]`                                               |
| GET    | `/packages`        | `[Package]`                                                |
| GET    | `/journey`         | `[JourneyStep]`                                            |
| GET    | `/articles`        | `[Article]`                                                |
| GET    | `/articles/:id`    | `Article`                                                  |
| GET    | `/tests`           | `[LabTest]`                                                |
| GET    | `/reports`         | `{ files: [ReportFile], note: string }`                    |
| GET    | `/clinics`         | `{ clinics: [Clinic], transparency: string }`              |
| GET    | `/prescription`    | `Prescription`                                             |
| GET    | `/profile`         | `UserProfile`                                              |
| GET    | `/quiz`            | `[QuizQuestion]`                                           |
| GET    | `/chat`            | `{ coordinatorName, coordinatorStatus, messages, replies }`|
| POST   | `/chat/reply`      | body `{ text, turn }` → `{ text, time }`                   |

### JSON conventions

- **Colors** (`Article.gradient`) are hex strings: `["#1F4D42", "#3A7A66"]`.
- **Enums** are strings: journey `status` ∈ `done|now|todo`; report `status` ∈
  `interpreted|reviewing`.
- Journey `route` is a go_router path (e.g. `/book`, `/home/tests`) or `null`.

## Project layout

```
backend/
├─ main.go                     # load config → connect → migrate → seed → serve
└─ internal/
   ├─ config/                  # env loading (.env + os env)
   ├─ database/                # GORM connect, AutoMigrate, idempotent Seed()
   ├─ models/                  # GORM entities + JSON contract
   ├─ seed/                    # initial dataset (ported from the old Flutter mocks)
   ├─ handlers/                # Gin handlers, one per resource
   └─ router/                  # routes + CORS
```
