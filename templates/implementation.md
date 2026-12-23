# Implementation — {{FEATURE_ID}} {{FEATURE_NAME}}

| Field | Value |
|---|---|
| PR | {{PR_URL}} |
| Merge commit | `<sha>` (filled after H2) |
| Spec | [legacy-spec.md](legacy-spec.md) v`<n>` |
| QA | [qa-report.md](qa-report.md): PASS (round `<n>`) |

## 1. Overview

What the feature does, in 3–5 sentences.

```mermaid
sequenceDiagram
    actor U as User
    participant V as Vue SPA
    participant H as Go handler
    participant S as Service
    participant R as Repository (sqlc)
    participant DB as MySQL
    U->>V: action
    V->>H: POST /api/v2/...
    H->>S: call
    S->>R: query
    R->>DB: SQL
    DB-->>R: rows
    R-->>S: model
    S-->>H: result / domain error
    H-->>V: JSON envelope
```

## 2. API endpoints

| Method | Path | Auth | Request | Responses | Handler |
|---|---|---|---|---|---|

## 3. SPA routes & pages

| Route | Page component | Calls | Notes |
|---|---|---|---|

## 4. Data

### sqlc queries

| Name | Purpose | Tables | Index used |
|---|---|---|---|

### Goose migrations

| File | Change | Additive? |
|---|---|---|

## 5. Side effects

## 6. Configuration

| Env var | Default | Purpose |
|---|---|---|

## 7. Stubs

| Interface | Current adapter | Replaced by feature |
|---|---|---|

## 8. Deviations from legacy

| Item | Legacy | New | Reason / H1 approval |
|---|---|---|---|

## 9. Legacy → New mapping

| Legacy (file:line / method / view) | New (path::symbol / page) | BR |
|---|---|---|
| `app/Http/Controllers/Auth/LoginController.php:42 login()` | `backend/internal/auth/service.go::Login` | BR-001 |

## 10. Operations

- Logs: fields and messages to watch
- Metrics / dashboards
- Proxy flag: `<flag name>`, and the commands to turn it on and off
