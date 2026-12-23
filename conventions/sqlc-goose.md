# Convention — sqlc + Goose (MySQL)

Audience: FOUNDATION, IMPLEMENT and QA agents.

## Goose

### Location & naming

- Directory: `backend/migrations/`
- Create a file: `goose -dir backend/migrations create <snake_case_description> sql`
- One logical change per file. Always include `-- +goose Up` and `-- +goose Down`.

### Baseline (Phase 0.3, once)

1. Dump the legacy schema without data: `mysqldump --no-data --skip-comments --skip-add-drop-table <db> > baseline.sql`.
2. Convert it to `00001_baseline.sql`:
   - Every `CREATE TABLE` becomes `CREATE TABLE IF NOT EXISTS`.
   - Keep Laravel's `migrations` table (frozen, but it exists).
   - The `-- +goose Down` section is **intentionally empty**, with a comment. Never drop legacy tables.
3. Run `goose up` on the existing DB. Because of `IF NOT EXISTS`, it only records version 1 in `goose_db_version`.
4. Run `goose up` on a fresh DB: it builds the full schema (used by tests and the parity harness).

### Additive-only rule (during transition)

| Allowed | Forbidden |
|---|---|
| `CREATE TABLE` | `DROP TABLE`, `RENAME TABLE` |
| `ADD COLUMN ... NULL` or with `DEFAULT` | `DROP COLUMN`, `RENAME COLUMN`, `CHANGE` |
| `ADD INDEX` (prefer `ALGORITHM=INPLACE, LOCK=NONE`) | Narrowing `MODIFY` (type/length/nullability) |
| New FK on new tables only | New FK/constraint on legacy tables that Laravel writes to |

Each migration's `Down` must reverse its own `Up` and must be tested with up → down → up on a fresh DB.

## sqlc

### `backend/sqlc.yaml`

```yaml
version: "2"
sql:
  - engine: "mysql"
    schema: "migrations"            # sqlc understands goose annotations
    queries: "internal/*/queries.sql"
    gen:
      go:
        package: "sqlc"
        out: "internal/db/sqlc"
        emit_interface: true
        emit_json_tags: false
        emit_empty_slices: true
        emit_result_struct_pointers: false
        overrides:
          - db_type: "tinyint"
            go_type: "bool"
            unsigned: false
```

> Adjust overrides in Phase 0.3 after inspecting the real schema (e.g. `tinyint(1)` booleans, `json`, `decimal`).

### Query rules

1. Queries live in the domain folder: `internal/<feature>/queries.sql`. Names are `PascalCase` and prefixed by domain to avoid collisions: `-- name: AuthGetUserByEmail :one`.
2. Select **explicit columns**, never `SELECT *`, so legacy column additions do not break generated code.
3. Replicate Eloquent semantics explicitly:
   - global scopes (e.g. `deleted_at IS NULL`, tenant scopes)
   - default ordering if the legacy code relies on it
   - `updated_at = NOW()` on update (or the clock value passed in, see ADR-005)
4. Mirror Eloquent eager loading with JOINs or batched `IN (sqlc.slice(ids))` queries. **No N+1.**
5. Every query used by a hot path must hit an index. QA checks with `EXPLAIN`.
6. Generated code in `internal/db/sqlc` is never hand-edited, and CI fails if `sqlc generate` produces a diff.

## DSN

```text
user:pass@tcp(host:3306)/db?parseTime=true&loc=<per ADR-005>&charset=utf8mb4&collation=utf8mb4_unicode_ci
```
