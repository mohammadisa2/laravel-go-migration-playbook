# QA Report — {{FEATURE_ID}} {{FEATURE_NAME}} — Round {{QA_ROUND}}/3

| Field | Value |
|---|---|
| PR / head SHA | {{PR_URL}} @ `<sha>` |
| Spec version | v`<n>` |
| Reviewer session | `<id>` (independent from Stage 2: yes) |
| **Verdict** | **PASS / FAIL: IMPL / FAIL: SPEC / ESCALATE** |

## Summary

| Severity | Spec (A) | Implementation (B+C) |
|---|---|---|
| Blocker | 0 | 0 |
| Major | 0 | 0 |
| Minor | 0 | 0 |
| Nit | 0 | 0 |

## Part A — Spec audit

Legacy files independently visited: `...`

| ID | Severity | Finding | Evidence | Expected fix |
|---|---|---|---|---|
| QA-A-01 | | | `path:line` | add BR / fix message / ... |

## Part B — Automated verification

| Check | Command | Exit | Result |
|---|---|---|---|
| Go build/vet/lint | `go build ./... && go vet ./... && golangci-lint run` | 0 | |
| sqlc diff | `sqlc generate && git diff --exit-code` | 0 | |
| Goose up/down/up | | 0 | |
| Go tests (+race) | `go test ./... -race` | 0 | `<n>` passed |
| Service coverage | `go tool cover -func` | — | `<x>%` (≥ 80%) |
| vue-tsc / eslint | | 0 | |
| Vitest | | 0 | `<n>` passed |
| Playwright | `--grep @{{FEATURE_SLUG}}` | 0 | `<n>` passed |
| FE build | | 0 | |
| Parity | `make parity FEATURE={{FEATURE_SLUG}}` | 0 | `<n>/<n>` PS passed |

### Traceability spot-check

| BR | Code verified | Test asserts correctly | PS passes | Note |
|---|---|---|---|---|
| BR-001 | ✅ | ✅ | ✅ | |

### Migration & query checks

- Additive-only: ✅ / ❌
- `EXPLAIN` results for hot-path queries:

## Part C — Code review

| ID | Severity | Area | Finding | Evidence | Expected fix |
|---|---|---|---|---|---|
| QA-C-01 | | Security | | `path:line` | |

## Previous rounds

| Round | Verdict | Open findings carried over |
|---|---|---|

## Escalation

_Only if round 3 fails: recurring findings, root-cause hypothesis, and decision options for the human._

## Next stage

`STAGE_4_DOCS` | `STAGE_2_IMPLEMENT (round n+1)` | `STAGE_1_SPEC` | `ESCALATE_TO_HUMAN`
