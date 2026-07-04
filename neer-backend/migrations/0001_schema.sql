-- নীড় initial schema.
--
-- Conventions:
--   • IDs from the existing Flutter catalog (e.g. 'farhana', 's3', 'hormone_f')
--     are TEXT primary keys so the API contract stays stable.
--   • Per-user records use UUIDs.
--   • Prices and amounts are stored in plain Taka (INT) — no decimals.
--   • Bengali content lives in TEXT columns; Postgres handles UTF-8 natively.

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;  -- gen_random_uuid()

-- ── Auth ─────────────────────────────────────────────────────────────────────

CREATE TABLE accounts (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    anon_id    TEXT        NOT NULL UNIQUE,             -- e.g. "নীড়-৪৮২১৯"
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE refresh_tokens (
    id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id  UUID        NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    token_hash  BYTEA       NOT NULL,                    -- bcrypt(refresh-secret)
    issued_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    expires_at  TIMESTAMPTZ NOT NULL,
    revoked_at  TIMESTAMPTZ
);
CREATE INDEX refresh_tokens_account_idx ON refresh_tokens(account_id) WHERE revoked_at IS NULL;

-- ── Catalogs (read-only from the client) ────────────────────────────────────

CREATE TABLE doctors (
    id               TEXT PRIMARY KEY,
    name             TEXT NOT NULL,
    specialty        TEXT NOT NULL,
    rating           NUMERIC(2,1) NOT NULL,
    experience_years INT NOT NULL,
    bmdc_reg         TEXT NOT NULL,
    emoji            TEXT NOT NULL,
    sort_order       INT  NOT NULL DEFAULT 0
);

CREATE TABLE time_slots (
    id         TEXT PRIMARY KEY,
    label      TEXT NOT NULL,
    available  BOOL NOT NULL DEFAULT TRUE,
    sort_order INT  NOT NULL DEFAULT 0
);

CREATE TABLE packages (
    id          TEXT PRIMARY KEY,
    name        TEXT NOT NULL,
    price       INT  NOT NULL,
    period      TEXT NOT NULL,
    description TEXT NOT NULL,
    features    TEXT[] NOT NULL DEFAULT '{}',
    featured    BOOL NOT NULL DEFAULT FALSE,
    badge       TEXT,
    sort_order  INT  NOT NULL DEFAULT 0
);

CREATE TABLE lab_tests (
    id                TEXT PRIMARY KEY,
    title             TEXT NOT NULL,
    description       TEXT NOT NULL,
    price             INT  NOT NULL,
    default_selected  BOOL NOT NULL DEFAULT FALSE,
    sort_order        INT  NOT NULL DEFAULT 0
);

CREATE TABLE clinics (
    id         TEXT PRIMARY KEY,
    name       TEXT NOT NULL,
    location   TEXT NOT NULL,
    emoji      TEXT NOT NULL DEFAULT '🏥',
    verified   BOOL NOT NULL DEFAULT TRUE,
    sort_order INT  NOT NULL DEFAULT 0
);

CREATE TABLE clinic_facts (
    clinic_id TEXT NOT NULL REFERENCES clinics(id) ON DELETE CASCADE,
    position  INT  NOT NULL,
    label     TEXT NOT NULL,
    value     TEXT,
    PRIMARY KEY (clinic_id, position)
);

CREATE TABLE articles (
    id            TEXT PRIMARY KEY,
    tag           TEXT NOT NULL,
    title         TEXT NOT NULL,
    banner_hook   TEXT NOT NULL,
    excerpt       TEXT NOT NULL,
    gradient_from TEXT NOT NULL,  -- hex like '#1F4D42'
    gradient_to   TEXT NOT NULL,
    sort_order    INT  NOT NULL DEFAULT 0
);

CREATE TYPE article_block_kind AS ENUM ('heading', 'paragraph');

CREATE TABLE article_blocks (
    article_id TEXT NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    position   INT  NOT NULL,
    kind       article_block_kind NOT NULL,
    text       TEXT NOT NULL,
    PRIMARY KEY (article_id, position)
);

-- Journey is a fixed sequence; per-user *progress* will overlay it later.
CREATE TYPE journey_status AS ENUM ('done', 'now', 'todo');

CREATE TABLE journey_steps (
    id          TEXT PRIMARY KEY,
    position    INT  NOT NULL UNIQUE,
    title       TEXT NOT NULL,
    description TEXT NOT NULL,
    status      journey_status NOT NULL,
    tag         TEXT,
    route       TEXT
);

-- ── User-owned data (per-account writes) ────────────────────────────────────

CREATE TABLE quiz_answers (
    account_id   UUID NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    question_idx INT  NOT NULL,
    option_idx   INT  NOT NULL,
    answered_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (account_id, question_idx)
);

CREATE TYPE booking_status AS ENUM ('pending', 'paid', 'cancelled');

CREATE TABLE bookings (
    id         UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID           NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    doctor_id  TEXT           NOT NULL REFERENCES doctors(id),
    slot_id    TEXT           NOT NULL REFERENCES time_slots(id),
    fee        INT            NOT NULL,
    status     booking_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ    NOT NULL DEFAULT now()
);
CREATE INDEX bookings_account_idx ON bookings(account_id);

CREATE TABLE test_bookings (
    id              UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id      UUID           NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    test_ids        TEXT[]         NOT NULL,
    home_collection BOOL           NOT NULL DEFAULT FALSE,
    total           INT            NOT NULL,
    status          booking_status NOT NULL DEFAULT 'pending',
    created_at      TIMESTAMPTZ    NOT NULL DEFAULT now()
);
CREATE INDEX test_bookings_account_idx ON test_bookings(account_id);

CREATE TYPE report_status AS ENUM ('interpreted', 'reviewing');

CREATE TABLE reports (
    id          UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id  UUID          NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    title       TEXT          NOT NULL,
    date_label  TEXT          NOT NULL,                     -- "২২ জুন"
    pages       INT           NOT NULL,
    status      report_status NOT NULL DEFAULT 'reviewing',
    emoji       TEXT          NOT NULL,
    storage_key TEXT          NOT NULL,                     -- S3 object key
    -- Envelope encryption: client encrypts with a DEK, ships the wrapped DEK.
    wrapped_dek BYTEA,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT now()
);
CREATE INDEX reports_account_idx ON reports(account_id);

CREATE TABLE prescriptions (
    id                 UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id         UUID        NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    title              TEXT        NOT NULL,
    date_label         TEXT        NOT NULL,                -- "২৪ জুন ২০২৬"
    consultation_no    TEXT        NOT NULL,                -- "#১০৪"
    doctor_name        TEXT        NOT NULL,
    doctor_credentials TEXT        NOT NULL,
    bmdc_reg           TEXT        NOT NULL,
    signature          TEXT        NOT NULL,
    next_call_label    TEXT        NOT NULL,                -- "১৪ দিন পর"
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX prescriptions_account_idx ON prescriptions(account_id);

CREATE TABLE medications (
    prescription_id UUID NOT NULL REFERENCES prescriptions(id) ON DELETE CASCADE,
    position        INT  NOT NULL,
    name            TEXT NOT NULL,
    instructions    TEXT NOT NULL,
    emoji           TEXT NOT NULL DEFAULT '💊',
    PRIMARY KEY (prescription_id, position)
);

CREATE TABLE chat_messages (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID        NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    from_me    BOOL        NOT NULL,
    text       TEXT        NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX chat_account_created_idx ON chat_messages(account_id, created_at DESC);

CREATE TABLE partner_links (
    account_id      UUID PRIMARY KEY REFERENCES accounts(id) ON DELETE CASCADE,
    partner_account UUID REFERENCES accounts(id) ON DELETE SET NULL,
    invite_code     TEXT NOT NULL UNIQUE,                  -- "N-৪৮২১৯"
    linked_at       TIMESTAMPTZ
);

COMMIT;
