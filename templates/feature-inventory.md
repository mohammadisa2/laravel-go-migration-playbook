# Feature Inventory

<!-- Dihasilkan Phase 0.1. Diperbarui setiap kali status fitur berubah. -->

- Legacy repo: `<path>` @ `<commit sha>`
- Laravel `<version>` · PHP `<version>` · generated `<YYYY-MM-DD>`
- Coverage: `<n>` routes, `<n>` commands, `<n>` scheduled tasks, `<n>` jobs → **unassigned: 0**

## Platform facts

| Item | Value | Evidence |
|---|---|---|
| Auth packages / guards | | `config/auth.php:L` |
| Session driver | | |
| Queue driver | | |
| Cache driver | | |
| Mail driver | | |
| Filesystem disks | | |
| Timezone / locale | | |
| Encrypted casts present | yes/no (tables) | |

## Features

| ID | Slug | Name | Entry points | Tables (R/W) | Side effects | Depends on | Size | Risk | Status |
|---|---|---|---|---|---|---|---|---|---|
| F-001 | auth-session | Login / Logout / Remember me | `POST /login`, `POST /logout` | `users` (R/W), `sessions` (W) | session, throttle, event `Login` | — | M | High (auth) | NOT_STARTED |
| F-002 | | | | | | F-001 | | | NOT_STARTED |

Status values: `NOT_STARTED`, `SPEC`, `H1`, `IMPLEMENT`, `QA`, `DOCS`, `H2`, `MERGED`, `ROLLED_OUT`, `DEPRECATED_LEGACY`, `BLOCKED`.

## Dependency graph

```mermaid
flowchart LR
    F001[F-001 auth-session] --> F002[F-002 ...]
```

## Migration order

| Order | Feature | Reason |
|---|---|---|
| 1 | F-001 auth-session | Required by every authenticated feature (ADR-001) |

## Risks

| # | Risk | Features | Mitigation |
|---|---|---|---|

## Open questions

| ID | Question | Owner | Answer |
|---|---|---|---|
| OQ-001 | | | |
