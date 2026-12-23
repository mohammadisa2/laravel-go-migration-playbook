# Legacy Spec — {{FEATURE_ID}} {{FEATURE_NAME}}

| Field | Value |
|---|---|
| Feature slug | `{{FEATURE_SLUG}}` |
| Legacy repo @ commit | `<sha>` |
| Author (agent/session) | |
| Spec version | v1 (bump on every revision) |
| Status | DRAFT → READY_FOR_H1 → APPROVED |
| Related ADRs | ADR-001, ... |

## 1. Scope

| Behavior | Classification | Notes |
|---|---|---|
| | In-Scope / Stub / Out-of-Scope | |

### Stub interfaces

For each Stub: the minimal interface the new code needs, and which future feature will replace it.

```go
// Example
type AuditLogger interface { Record(ctx context.Context, event string, userID int64) error }
```

## 2. Entry points

| Method | Legacy URI | Route name | Controller@action | Middleware | View | Evidence |
|---|---|---|---|---|---|---|

## 3. Flow

```mermaid
sequenceDiagram
    actor U as User
    participant C as Controller
    participant M as Model/DB
    U->>C: request
    C->>M: query
    M-->>C: result
    C-->>U: response/redirect
```

A step-by-step narrative, each step citing `path:line`.

## 4. Business rules

| ID | Rule (testable statement) | Evidence | Notes |
|---|---|---|---|
| BR-001 | When ..., the system ... | `app/...php:42` | |

## 5. Validation

| Field | Rules (Laravel) | Exact message(s) | Evidence |
|---|---|---|---|

## 6. Authorization

| Check | Where | Behavior on failure | Evidence |
|---|---|---|---|

## 7. Data contract

### Tables & columns

| Table | Column | R/W | Condition / value written | Evidence |
|---|---|---|---|---|

### Queries

The SQL equivalent of each Eloquent / query-builder call (including global scopes, ordering, limits, and eager loads).

```sql
-- BR-00x
SELECT ... FROM users WHERE email = ? AND deleted_at IS NULL LIMIT 1;
```

### Transactions & locking

### Eloquent behaviors

Casts, accessors, mutators, observers, model events, soft deletes, timestamps, `$hidden`, `$appends`.

## 8. Side effects

| Type | Detail (event/job/mail/cache key/session key/cookie/file/log/HTTP) | Trigger | Sync/Queued | Evidence |
|---|---|---|---|---|

## 9. UI behavior (Blade)

| View | Element / state | Behavior | Evidence |
|---|---|---|---|

Flash messages, redirects, conditional rendering, inline JS.

## 10. Configuration & env

| Key | Default | Effect | Evidence |
|---|---|---|---|

## 11. Edge cases & quirks

| ID | Description | Evidence | Proposed decision |
|---|---|---|---|
| QUIRK-001 | | | preserve / fix |

## 12. Parity scenarios

| ID | Title | Covers | File |
|---|---|---|---|
| PS-001 | Successful login | BR-001, BR-002 | `parity/scenarios/{{FEATURE_SLUG}}/PS-001-success.yaml` |

### Coverage check

| BR | PS |
|---|---|
| BR-001 | PS-001 |

## 13. Proposed new routes (for Stage 2)

| Legacy | New API | New SPA route |
|---|---|---|
| `POST /login` | `POST /api/v2/auth/login` | `/app/login` |

## 14. Open questions

| ID | Question | Why it matters | Answer (H1) |
|---|---|---|---|
| OQ-001 | | | |

## 15. Files visited

The complete list of legacy files read (proof of trace completeness).

## H1 Decisions

_Filled in by a human at gate H1._

- Approved by / date:
- OQ answers: (inline above)
- QUIRK decisions: QUIRK-001 = preserve | fix (reason)
- Scope changes:

## Final status

_Appended by Stage 4._
