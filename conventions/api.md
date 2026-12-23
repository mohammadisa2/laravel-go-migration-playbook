# Convention — HTTP API (`/api/v2`)

Audience: IMPLEMENT and QA agents. Final details are fixed by ADR-004.

## Resources & routes

- Base path: `/api/v2`
- Plural nouns, kebab-case: `/api/v2/users`, `/api/v2/password-resets`
- Actions that are not CRUD use sub-resources or verbs under the resource: `POST /api/v2/auth/login`, `POST /api/v2/auth/logout`
- Route registration: each feature exposes `Routes(deps) chi.Router`, mounted in `cmd/api`.

## Success envelope

```json
{ "data": { "id": 1, "email": "a@example.test" }, "meta": { "request_id": "01J..." } }
```

Lists:

```json
{ "data": [ ], "meta": { "page": 1, "per_page": 20, "total": 135, "request_id": "01J..." } }
```

## Error envelope

```json
{
  "error": {
    "code": "validation_failed",
    "message": "The given data was invalid.",
    "fields": { "email": ["The email field is required."] }
  },
  "meta": { "request_id": "01J..." }
}
```

| Domain error | HTTP | `code` |
|---|---|---|
| Validation | 422 | `validation_failed` |
| Unauthorized | 401 | `unauthenticated` |
| Forbidden | 403 | `forbidden` |
| Not found | 404 | `not_found` |
| Conflict | 409 | `conflict` |
| Rate limited | 429 | `too_many_requests` (+ `Retry-After`) |
| Unexpected | 500 | `internal_error` (no internals in message) |

`fields` keys match request JSON field names. Messages mirror the Laravel validation messages from the spec, unless H1 approved new ones.

## Conventions

- JSON uses `snake_case` keys (consistent with existing DB/Laravel naming).
- Timestamps are RFC 3339 in UTC unless ADR-005 says otherwise.
- Pagination: `?page=&per_page=` (max 100), mirroring the legacy `paginate()` defaults recorded in the spec.
- Idempotency: unsafe retried operations (payments, etc.) accept an `Idempotency-Key` header.
- Every response carries `X-Request-Id`.
- CSRF and cookie handling per ADR-001.
