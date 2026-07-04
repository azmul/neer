# নীড় (Neer) — developer shortcuts.
# Backend lives in ./backend (Go/Gin/Postgres), the app in ./mobile_app (Flutter).

.PHONY: help \
        backend-run backend-test backend-vet backend-swagger \
        app-get app-gen app-l10n app-analyze app-test app-run \
        verify

help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

# ── Backend ───────────────────────────────────────────────────────
backend-run: ## Run the API (migrates + seeds on start)
	cd backend && go run .

backend-vet: ## Static analysis
	cd backend && go vet ./...

backend-test: ## Unit tests
	cd backend && go test ./...

backend-swagger: ## Regenerate Swagger docs from handler annotations
	cd backend && swag init -g main.go --parseInternal --parseDependency -o docs

# ── App ───────────────────────────────────────────────────────────
app-get: ## Fetch Flutter dependencies
	cd mobile_app && flutter pub get

app-gen: ## Run build_runner codegen (*.g.dart)
	cd mobile_app && dart run build_runner build

app-l10n: ## Regenerate localizations
	cd mobile_app && flutter gen-l10n

app-analyze: ## Static analysis
	cd mobile_app && flutter analyze

app-test: ## Widget/unit tests
	cd mobile_app && flutter test

app-run: ## Run against a local backend (override BASE_URL as needed)
	cd mobile_app && flutter run --dart-define=API_BASE_URL=http://localhost:8080

# ── Web (Next.js in frontend/) ────────────────────────────────────
web-dev: ## Run the web app in dev mode (needs backend on :8080)
	cd frontend && npm run dev

web-build: ## Production build (type-checks all routes)
	cd frontend && npm run build

web-lint: ## Lint the web app
	cd frontend && npm run lint

# ── Combined ──────────────────────────────────────────────────────
verify: backend-vet backend-test app-analyze app-test web-lint web-build ## Full check (all three surfaces)
