# Convention — Git & Pull Requests

## Branches

| Work | Branch |
|---|---|
| Feature migration | `feat/migrate-{{FEATURE_SLUG}}` |
| Phase 0 foundation | `chore/foundation` |
| ADRs | `docs/adr-<nnn>-<slug>` |
| Fix after merge | `fix/<slug>` |

`main` is protected: no direct pushes, merge only via PR.

## Commits

Conventional commits, scoped by area:

```text
feat(auth): implement login service (BR-001..BR-006)
feat(auth-ui): add login page
test(auth): add parity scenarios PS-001..PS-008
chore(db): goose migration add users.last_login_ip
docs(auth): legacy spec, implementation notes, checklist
```

## Pull request lifecycle

1. **Stage 2** opens a **Draft PR** using [`templates/pr-description.md`](../templates/pr-description.md), with labels `migration` and `feature:{{FEATURE_SLUG}}`.
2. **Stage 3** posts the QA report as a PR comment (`gh pr comment --body-file qa-report.md`). On PASS, it marks the PR ready (`gh pr ready`).
3. **Stage 4** pushes docs commits to the same branch.
4. **H2 (human)**: reviews and merges with `gh pr merge --merge` (or the repo's convention).
5. After merge: `git checkout main && git pull --ff-only`.

## Never commit

`.env*` (except `.env.example`), `APP_KEY`, DB dumps with real data, credentials, `node_modules/`, build output, coverage output.
