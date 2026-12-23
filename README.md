# Laravel → Go Migration Playbook

Playbook **tool-agnostic** untuk memigrasi monolith **Laravel (Blade) + MySQL** ke stack baru, **fitur demi fitur**, dengan bantuan AI agent:

| Layer | Legacy | Target |
|---|---|---|
| Backend | Laravel (PHP) | **Go + chi** |
| Data access | Eloquent | **sqlc** (type-safe SQL) |
| Schema migration | Laravel migrations | **Goose** |
| Database | MySQL | **MySQL (shared selama transisi)** |
| UI | Blade | **Vue 3 + Vite + TypeScript (SPA)** |

Prompt di playbook ini bisa dipakai di agent apa pun (Antigravity, Claude Code, Codex, Cursor, Gemini CLI, dll.).

> Prompt agent ditulis dalam **Bahasa Inggris** supaya konsisten lintas model. Dokumen untuk manusia ditulis dalam **Bahasa Indonesia**.

---

## Cara pakai (TL;DR)

1. **Sekali di awal**, jalankan Phase 0:
   1. [`phase-0/0.1-legacy-recon.prompt.md`](phase-0/0.1-legacy-recon.prompt.md) → Feature Inventory + urutan migrasi
   2. [`phase-0/0.2-adr.prompt.md`](phase-0/0.2-adr.prompt.md) → keputusan arsitektur bersama (ADR)
   3. [`phase-0/0.3-foundation.prompt.md`](phase-0/0.3-foundation.prompt.md) → monorepo, platform Go, Goose baseline, Vue shell, parity harness, CI
2. **Untuk setiap fitur** (contoh: *"Migrasikan fitur Login"*), jalankan pipeline 4 stage. Detailnya ada di [`pipeline/orchestrator.md`](pipeline/orchestrator.md):

```mermaid
flowchart TD
    S1["Stage 1: SPEC (Legacy Archaeologist)"] --> H1{"H1: Human approve spec"}
    H1 -- revisi --> S1
    H1 -- ok --> S2["Stage 2: IMPLEMENT (Go + sqlc + Goose + Vue + tests) → Draft PR"]
    S2 --> S3["Stage 3: QA (konteks baru, independen)"]
    S3 -- "FAIL: IMPL (maks 3x)" --> S2
    S3 -- "FAIL: SPEC" --> S1
    S3 -- "gagal > 3x" --> ESC["Eskalasi ke manusia"]
    S3 -- PASS --> S4["Stage 4: DOCS"]
    S4 --> H2{"H2: Human approve & merge PR"}
    H2 --> R["Rollout: flip route di proxy → monitor → deprecate route Laravel"]
```

## Kenapa begini (bukan langsung implement → test → docs)

| Prinsip | Alasan |
|---|---|
| **Spec dulu** | Legacy Spec jadi kontrak bersama. Implementasi, QA, dan dokumentasi semuanya mengacu ke dokumen yang sama |
| **Parity test** | Unit test tidak membuktikan perilaku *sama dengan sistem lama*. Parity test membuktikannya |
| **QA independen** | QA berjalan dengan konteks baru, jadi tidak ikut membenarkan asumsi implementer |
| **QA boleh menolak spec** | Agent 1 (spec) juga diaudit, bukan cuma Agent 2 |
| **Phase 0 sekali jalan** | Fondasi, baseline skema, dan ADR tidak dibuat ulang di tiap fitur |
| **Human gate H1 & H2** | Manusia menyetujui pemahaman logika lama (H1) dan hasil akhir (H2) |

Semua prinsip ada di [`00-principles.md`](00-principles.md).

## Struktur repo

```text
.
├── 00-principles.md          # aturan main global
├── conventions/              # standar teknis (dibaca agent)
│   ├── go-backend.md
│   ├── sqlc-goose.md
│   ├── vue-frontend.md
│   ├── api.md
│   └── git-pr.md
├── phase-0/                  # sekali jalan
│   ├── 0.1-legacy-recon.prompt.md
│   ├── 0.2-adr.prompt.md
│   ├── 0.3-foundation.prompt.md
│   └── adr-backlog.md
├── pipeline/                 # per fitur
│   ├── orchestrator.md
│   ├── stage-1-spec.prompt.md
│   ├── stage-2-implement.prompt.md
│   ├── stage-3-qa.prompt.md
│   └── stage-4-docs.prompt.md
├── templates/                # format output tiap stage
├── docs/implementation-plan.md  # desain & keputusan asal playbook ini
└── scripts/check-prompts.sh  # validasi struktur prompt
```

## Struktur monorepo target (hasil Phase 0.3)

```text
new-app/
├── backend/            # Go chi + sqlc + Goose
│   ├── cmd/api/
│   ├── internal/platform/   # config, db, httpx, auth, errors, logging, validation
│   ├── internal/<feature>/  # handler.go, service.go, repository.go, queries.sql
│   └── migrations/          # Goose
├── frontend/           # Vue 3 + Vite + TS
├── parity/             # parity harness + skenario per fitur
├── deploy/             # docker compose, reverse proxy (feature-flag routing)
└── docs/
    ├── adr/
    ├── playbook/       # salinan repo ini
    └── migration/
        ├── index.md
        ├── feature-inventory.md
        └── <feature>/  # legacy-spec, implementation, qa-report, checklist, handoff
```

## Variabel prompt

Semua prompt memakai placeholder berikut. Isi sebelum dipakai:

| Placeholder | Contoh |
|---|---|
| `{{LEGACY_REPO}}` | `/path/to/laravel-app` |
| `{{NEW_REPO}}` | `/path/to/new-app` |
| `{{FEATURE_ID}}` | `F-001` |
| `{{FEATURE_SLUG}}` | `auth-login` |
| `{{FEATURE_NAME}}` | `Login` |
| `{{QA_ROUND}}` | `1` |
| `{{PR_URL}}` | `https://github.com/org/new-app/pull/12` |

## Validasi playbook

```bash
./scripts/check-prompts.sh
npx --yes markdownlint-cli2 "**/*.md"
```
