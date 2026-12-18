# MegaJob developer entry points. Run `make help`.
# Targets match TerraReality and ol1n_platform_kit (gen, gen-check, test, lint).
SHELL := /bin/bash
API := services/api
-include .env
export

.PHONY: help setup migrate api worker demo console gen gen-go gen-clients gen-check gen-check-go test test-go test-contracts test-mobile lint

help: ## List targets
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies (npm, Go)
	@[ -f .env ] || cp .env.example .env
	npm install
	cd $(API) && go mod download

migrate: ## Apply MegaJob + platform kit migrations (MIGRATE_DATABASE_URL or DATABASE_URL)
	cd $(API) && go run ./cmd/migrate

api: ## Run the API (DATABASE_URL)
	cd $(API) && go run ./cmd/api

worker: ## Run background jobs: held shifts turn firm on time (DATABASE_URL)
	cd $(API) && go run ./cmd/worker

demo: ## Create the demo job "Koupelna Vinohrady" (DATABASE_URL, S3_ENDPOINT, TEST_LOGINS; docs/demo.md)
	cd $(API) && go run ./cmd/demo

console: ## Run the coordinator console on :5173 (API_URL)
	npm run dev:console

# Generated files checked by gen-check (never edit them by hand, CLAUDE.md).
GEN_GO_PATHS := $(API)/internal/api/gen $(API)/internal/db
GEN_CLIENT_PATHS := packages/contracts/ts/schema.d.ts packages/contracts/dart

gen: gen-go gen-clients ## Regenerate code from the contract (Go server, TS + Dart clients)

gen-go: ## Go server from packages/contracts/openapi.yaml, queries from services/api/queries (sqlc)
	cd $(API) && go tool oapi-codegen -config oapi-codegen.yaml ../../packages/contracts/openapi.yaml
	cd $(API) && sqlc generate

gen-clients: ## TS + Dart clients
	npm run gen

# Fails on modified *and* on new untracked generated files.
define check_clean
	@git diff --exit-code -- $(1) && test -z "$$(git status --porcelain --untracked-files=all -- $(1))" \
		|| { git status --short -- $(1); echo "generated code is out of date: run make gen and commit"; exit 1; }
endef

gen-check: gen ## Fail if generated code is out of date
	$(call check_clean,$(GEN_GO_PATHS) $(GEN_CLIENT_PATHS))

gen-check-go: gen-go ## gen-check for the Go side only
	$(call check_clean,$(GEN_GO_PATHS))

test: test-go test-contracts test-mobile ## All tests (integration tests need TEST_DATABASE_URL)

test-go:
	cd $(API) && go test -race ./...

test-contracts: ## Contracts and console: type checks, unit tests
	npm run check
	npm test

test-mobile: ## Craftsman app: analyze and widget tests
	cd apps/mobile && flutter pub get && flutter analyze && flutter test

lint: ## go vet + staticcheck
	cd $(API) && go vet ./... && go tool staticcheck $$(go list ./... | grep -v /internal/api/gen)
