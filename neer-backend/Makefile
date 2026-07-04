# neer-backend — common developer tasks.
# Run `make help` for the menu.

.PHONY: help tidy build run test test-v lint fmt vet \
        dev dev-down dev-logs psql seed health curl-doctors curl-anon

help:                  ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

tidy:                  ## go mod tidy
	go mod tidy

build:                 ## Build all binaries into ./bin
	mkdir -p bin
	go build -o bin/api  ./cmd/api
	go build -o bin/worker ./cmd/worker

run:                   ## Run the API server locally (needs `make dev` first)
	go run ./cmd/api

test:                  ## Run unit tests
	go test ./...

test-v:                ## Verbose tests
	go test -v ./...

vet:                   ## go vet
	go vet ./...

fmt:                   ## Format the codebase
	gofmt -s -w .

lint: vet              ## Static checks (vet + gofmt diff)
	@diff=$$(gofmt -s -l .); \
	if [ -n "$$diff" ]; then echo "gofmt diff:\n$$diff"; exit 1; fi

# ── Dev stack (Postgres + MinIO) ─────────────────────────────────────────────
dev:                   ## Start Postgres + MinIO (background)
	docker-compose -f deploy/docker-compose.yml up -d
	@echo "Waiting for Postgres to be ready..."
	@until docker exec neer-postgres pg_isready -U neer >/dev/null 2>&1; do sleep 1; done
	@echo "OK — Postgres ready on :5432, MinIO on :9000 / :9001"

dev-down:              ## Stop the dev stack
	docker-compose -f deploy/docker-compose.yml down

dev-logs:              ## Tail dev-stack logs
	docker-compose -f deploy/docker-compose.yml logs -f --tail=50

psql:                  ## Open a psql shell against the dev DB
	docker exec -it neer-postgres psql -U neer -d neer

# ── Smoke ────────────────────────────────────────────────────────────────────
health:                ## curl /healthz
	curl -s http://localhost:8080/healthz | jq .

curl-doctors:          ## curl /v1/catalog/doctors
	curl -s http://localhost:8080/v1/catalog/doctors | jq .

curl-anon:             ## POST /v1/auth/anonymous
	curl -s -X POST http://localhost:8080/v1/auth/anonymous | jq .
