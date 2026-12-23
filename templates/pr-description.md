# PR template — feature migration

Copy the block below into the PR body (`gh pr create --draft --body-file`).

```markdown
## Migrate {{FEATURE_ID}} — {{FEATURE_NAME}}

### Ringkasan
What this PR migrates from Laravel to Go + Vue, in 2–3 sentences.

### Perubahan Utama
- **Backend** (`backend/internal/{{FEATURE_SLUG}}`): endpoints, services, queries
- **Database**: Goose migrations (additive only), or "none"
- **Frontend** (`frontend/src/features/{{FEATURE_SLUG}}`): pages, routes
- **Parity**: `<n>` scenarios
- **Proxy**: flag `<flag>` (default off)

### Catatan Deploy / Konfigurasi
Env vars, migrations to run, flag rollout plan, breaking notes.

### Hasil Verifikasi
| Check | Result |
|---|---|
| Go tests | `<n>` passed, coverage `<x>%` |
| Frontend tests | `<n>` passed |
| E2E | `<n>` passed |
| Parity | `<n>/<n>` |
| QA verdict | PASS (round `<n>`) |

### Traceability
Link: `docs/migration/{{FEATURE_SLUG}}/handoff.md#traceability-matrix-maintained-by-implement`

### Checklist
- [ ] Spec approved (H1)
- [ ] QA PASS
- [ ] Docs complete
- [ ] Ready for H2
```
