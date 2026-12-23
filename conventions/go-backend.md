# Convention — Go Backend (chi)

Audience: IMPLEMENT and QA agents. These rules are mandatory.

## Stack

| Concern | Choice |
|---|---|
| Go | latest stable (pin in `go.mod` `go` directive) |
| Router | `github.com/go-chi/chi/v5` (+ `chi/middleware`) |
| DB driver | `github.com/go-sql-driver/mysql` via `database/sql` |
| Queries | `sqlc` (see `sqlc-goose.md`) |
| Migrations | `github.com/pressly/goose/v3` |
| Logging | `log/slog` (JSON handler in prod) |
| Config | env vars → typed struct (`github.com/caarlos0/env/v11`) |
| Validation | `github.com/go-playground/validator/v10` |
| Password | `golang.org/x/crypto/bcrypt` (verifies Laravel `$2y$` hashes) |
| Testing | stdlib `testing` + `github.com/stretchr/testify` + `github.com/testcontainers/testcontainers-go/modules/mysql` |
| Lint | `golangci-lint` (config committed at `backend/.golangci.yml`) |

## Layout

```text
backend/
├── cmd/api/main.go                # wiring only: config, db, router, server
├── internal/
│   ├── platform/
│   │   ├── config/                # typed env config
│   │   ├── db/                    # *sql.DB, tx helper, sqlc Queries factory
│   │   ├── httpx/                 # JSON encode/decode, error envelope, middleware
│   │   ├── auth/                  # session/token per ADR-001, middleware, current user
│   │   ├── errors/                # domain error types → HTTP mapping
│   │   ├── logging/
│   │   ├── laravelcompat/         # APP_KEY decrypt, bcrypt helpers, etc. (per ADRs)
│   │   └── validation/
│   └── <feature>/
│       ├── handler.go             # HTTP only: decode → service → encode
│       ├── service.go             # business rules (BR-xxx live here)
│       ├── repository.go          # wraps sqlc Queries; no business logic
│       ├── queries.sql            # sqlc input for this domain
│       ├── dto.go                 # request/response structs + validation tags
│       ├── routes.go              # func Routes(deps) chi.Router
│       └── *_test.go
├── internal/db/sqlc/              # generated code (do not edit)
├── migrations/                    # goose files
├── sqlc.yaml
└── .golangci.yml
```

## Rules

1. **Layering**: handler → service → repository. Handlers never call sqlc directly; repositories never contain business rules.
2. **Interfaces at the consumer**: the service defines the small repository interface it needs (enables unit tests with fakes).
3. **Business rules are traceable**: each function implementing a rule carries a comment `// BR-003: <short text>`.
4. **Transactions**: services own transaction boundaries via `platform/db.WithTx(ctx, func(q *sqlc.Queries) error)`. Mirror the legacy `DB::transaction` boundaries recorded in the spec.
5. **Errors**: return typed domain errors (`errors.NotFound`, `errors.Validation`, `errors.Forbidden`, `errors.Conflict`, `errors.Unauthorized`). Only `httpx` maps them to HTTP. Never leak SQL errors to clients.
6. **Context**: every exported function that does I/O takes `ctx context.Context` as its first parameter.
7. **Time**: use an injectable `Clock` interface in services that depend on "now" (needed for deterministic tests and parity).
8. **No global state** besides `main` wiring. Dependencies are passed explicitly.
9. **Logging**: structured `slog` with `request_id`, `user_id`, and `feature`. Never log passwords, tokens, or full PII.
10. **Laravel parity helpers** live in `platform/laravelcompat` only (decrypt, hash, serialization quirks).
11. **Soft deletes**: every query on a soft-deleting table filters `deleted_at IS NULL` unless the spec says otherwise (see ADR-006).
12. **Timestamps**: when writing to Laravel tables, set `created_at` / `updated_at` exactly like Eloquent would (see ADR-005).

## Testing requirements

| Level | Scope | Tooling | Minimum |
|---|---|---|---|
| Unit | `service.go` business rules with fake repos | `testing` + testify | every BR has ≥1 test, service coverage ≥ 80% |
| Integration | repository + handler against real MySQL | testcontainers MySQL + goose up | happy path + each error branch in spec |
| Parity | behavior vs Laravel | `parity/` runner | 100% of `PS-xxx` for the feature |

Test names reference rules: `TestLogin_BR003_LocksAfterFiveFailures`.

## Commands (must pass)

```bash
cd backend
go build ./...
go vet ./...
golangci-lint run
sqlc generate && git diff --exit-code -- internal/db/sqlc
go test ./... -race -cover
```
