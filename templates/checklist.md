# Checklist — {{FEATURE_ID}} {{FEATURE_NAME}}

## Gates

- [ ] Legacy Spec v`<n>` approved at **H1** by `<name>` on `<date>`
- [ ] QA verdict **PASS** (round `<n>`), report: [qa-report.md](qa-report.md)
- [ ] Docs complete (implementation + mapping)
- [ ] PR approved and merged at **H2** by `<name>`, merge commit `<sha>`

## Business rules

| BR | Implemented (path::symbol) | Unit/integration test | Parity | Status |
|---|---|---|---|---|
| BR-001 | | | PS-001 | ✅ |

## Parity scenarios

| PS | Covers | Result |
|---|---|---|
| PS-001 | BR-001 | ✅ |

## Quirks

| QUIRK | H1 decision | Implemented as decided |
|---|---|---|

## Quality

- [ ] Backend build / vet / lint / sqlc diff / goose up-down-up / tests (race)
- [ ] Service coverage ≥ 80%
- [ ] Frontend type-check / lint / unit / e2e / build
- [ ] Migrations additive only
- [ ] No secrets committed

## Rollout

- [ ] Deployed to staging; smoke test passed
- [ ] Proxy flag `<flag>` turned on in staging; parity re-run against staging
- [ ] Proxy flag turned on in production at `<datetime>`
- [ ] Monitoring window (`<duration>`): error rate and latency within thresholds
- [ ] Rollback procedure tested: `<command>`
- [ ] Laravel routes marked deprecated (comment + log warning), with a removal ticket created
