# Migration Playbook: Laravel (Blade + MySQL) → Go chi + sqlc + Goose + Vue 3

## Goal

Bikin **playbook workflow agent yang tool-agnostic** (dokumen SOP + prompt + template). Playbook ini dipakai berulang untuk memigrasi puluhan fitur Laravel monolith Blade ke stack baru, satu fitur per eksekusi. Contoh pemakaiannya: *"Tolong migrasikan fitur Login"*.

Sesi ini **hanya menghasilkan dokumen workflow**, belum menyentuh kode aplikasi.

### Verdict atas workflow awal

Workflow 4 langkah lo **arahnya benar** (migrasi bertahap per fitur dengan pola Strangler Fig), tapi butuh 6 perbaikan supaya jadi best practice:

| # | Masalah di workflow awal | Perbaikan |
|---|---|---|
| 1 | Dokumentasi baru dibuat di akhir, jadi QA nggak punya patokan | **Legacy Spec dibuat paling awal** dan jadi kontrak untuk Implement, QA, dan Docs |
| 2 | Unit test tidak membuktikan perilaku sama dengan sistem lama | Ditambah **behavioral parity test** (skenario yang sama dijalankan ke Laravel dan Go) |
| 3 | Push ke GitHub sebelum QA | Push ke **branch + Draft PR**. QA dan approval manusia jadi gerbang sebelum merge |
| 4 | QA berisiko ikut membenarkan asumsi Agent 2 | QA berjalan dengan **konteks baru (independen)**, boleh menolak spec maupun implementasi |
| 5 | Fondasi berisiko dibuat ulang di tiap fitur | Ditambah **Phase 0 (sekali jalan)**: inventaris, fondasi, baseline Goose, ADR |
| 6 | Batas fitur kabur | Spec wajib punya **In-Scope / Stub / Out-of-Scope** + dependency map |

---

## Keputusan yang sudah dikunci (hasil sesi grill)

| Area | Keputusan |
|---|---|
| Cutover | **Strangler**: Laravel dan Go jalan bersamaan, reverse proxy mengarahkan route per fitur |
| Database | **DB MySQL yang sama** selama transisi. Redesign skema dilakukan **setelah** semua fitur pindah |
| Perubahan skema | Laravel migrations **dibekukan**. Semua perubahan lewat **Goose**, wajib *additive* (tanpa drop/rename) |
| API | Boleh desain ulang: Go jadi **JSON API** (`/api/v2/...`) |
| UI | Blade diganti **Vue 3 + Vite + TypeScript** (SPA) |
| Scope per fitur | **End-to-end**: backend Go + halaman Vue dalam satu pipeline |
| Repo | **Monorepo**: `/backend`, `/frontend`, `/docs`, `/parity`. **1 PR per fitur** |
| Struktur Go | Per-domain `internal/<feature>/{handler,service,repository}` + `internal/platform` |
| Parity | Skenario Given/When/Then dijalankan ke Laravel (form HTTP) dan Go (JSON). Yang dibandingkan adalah state DB + hasil bisnis |
| Auth transisi | Ditetapkan sekali di **Phase 0 (ADR)**. Fitur Auth wajib jadi migrasi pertama |
| Urutan fitur | Phase 0 bikin **Feature Inventory + dependency graph** |
| Human gate | **H1** setelah Legacy Spec, **H2** sebelum merge PR |
| Loop QA | Maks **3 putaran** QA → Implement, setelah itu eskalasi ke lo |
| QA vs Spec | QA **boleh menolak Legacy Spec** (kerjaan balik ke agent Spec) |
| Dokumen | `docs/migration/<feature>/` di monorepo + index global |
| Runtime | **Tool-agnostic** (prompt bisa dipakai di Antigravity, Claude Code, Codex, Cursor, dll.) |

---

## Arsitektur masa transisi

```mermaid
flowchart LR
    U[Browser] --> P["Reverse Proxy (Nginx/Caddy)"]
    P -- "/app/* (fitur sudah migrasi)" --> V["Vue 3 SPA (static)"]
    P -- "/api/v2/*" --> G["Go chi API"]
    P -- "selain itu" --> L["Laravel Blade (legacy)"]
    V --> G
    G --> DB[("MySQL (shared)")]
    L --> DB
    G -. "ADR: auth/session lintas sistem" .- L
```

Routing di proxy pakai **feature flag per route**, jadi rollback cukup dengan membalikkan flag ke Laravel.

---

## Ringkasan workflow

```mermaid
flowchart TD
    subgraph P0["Phase 0 — sekali jalan"]
        A0["0.1 Legacy Recon → Feature Inventory + Dependency Graph"] --> B0["0.2 ADRs (auth transisi, API, error, enkripsi, timezone, dll.)"]
        B0 --> C0["0.3 Foundation: monorepo, Go platform, Goose baseline, sqlc, Vue shell, parity harness, CI"]
    end
    P0 --> S1
    subgraph PF["Per fitur — diulang puluhan kali"]
        S1["Stage 1: SPEC agent (Legacy Archaeologist)"] --> H1{"H1: Human approve spec?"}
        H1 -- revisi --> S1
        H1 -- ok --> S2["Stage 2: IMPLEMENT agent (Go + sqlc + Goose + Vue + tests) → branch + Draft PR"]
        S2 --> S3["Stage 3: QA agent (konteks baru, independen)"]
        S3 -- "FAIL: implementasi (≤3x)" --> S2
        S3 -- "FAIL: spec kurang" --> S1
        S3 -- "FAIL >3x" --> ESC["Eskalasi ke manusia + blocker report"]
        S3 -- PASS --> S4["Stage 4: DOCS agent (implementation, checklist, mapping)"]
        S4 --> H2{"H2: Human approve & merge PR"}
        H2 --> R["Rollout: flip route di proxy → monitor → tandai route Laravel deprecated"]
    end
```

---

## Proposed Changes (isi playbook yang akan ditulis)

Lokasi yang diusulkan: `/Users/mohammadisa/.gemini/antigravity/scratch/laravel-go-migration-playbook/`. Nantinya folder ini **disalin ke `/docs/playbook/` di monorepo baru**.

### Struktur file playbook

```text
laravel-go-migration-playbook/
├── README.md                         # cara pakai, diagram, aturan main
├── 00-principles.md                  # aturan global (strangler, shared DB, additive schema, gates)
├── conventions/
│   ├── go-backend.md                 # layout, chi, error, logging, config, testing
│   ├── sqlc-goose.md                 # baseline, naming migration, aturan additive, query per domain
│   ├── vue-frontend.md               # Vite+TS, router, state, API client, testing
│   ├── api.md                        # REST /api/v2, envelope, error format, pagination, validasi
│   └── git-pr.md                     # branch, commit, PR template, label, merge
├── phase-0/
│   ├── 0.1-legacy-recon.prompt.md
│   ├── 0.2-adr.prompt.md
│   ├── 0.3-foundation.prompt.md
│   └── adr-backlog.md                # daftar ADR wajib
├── pipeline/
│   ├── stage-1-spec.prompt.md
│   ├── stage-2-implement.prompt.md
│   ├── stage-3-qa.prompt.md
│   ├── stage-4-docs.prompt.md
│   └── orchestrator.md               # urutan, handoff, loop, eskalasi (untuk manusia / agent induk)
└── templates/
    ├── feature-inventory.md
    ├── adr.md
    ├── legacy-spec.md
    ├── parity-scenario.yaml
    ├── implementation.md
    ├── qa-report.md
    ├── checklist.md
    ├── handoff.md                    # format serah-terima antar agent
    └── pr-description.md
```

---

### Phase 0 — Fondasi (sekali jalan)

#### [NEW] `phase-0/0.1-legacy-recon.prompt.md`

Agent menyisir repo Laravel. Sumber yang dibaca:

- `routes/*.php` (`php artisan route:list --json` kalau bisa dijalankan)
- Controllers, FormRequests, Policies/Gates, Middleware (`Kernel.php` atau `bootstrap/app.php`)
- Models (casts, accessors/mutators, scopes, relations, observers, SoftDeletes, `$hidden`, `$appends`)
- Events/Listeners, Jobs/Queues, Mail/Notifications, Scheduler (`Console/Kernel`), Commands
- `config/*`, `.env.example`, `composer.json` (package seperti Sanctum/Fortify/Spatie), Blade views + JS di view
- Skema DB: `mysqldump --no-data` + `database/migrations` + seeders

**Output: `docs/migration/feature-inventory.md`** berisi daftar fitur (ID `F-xxx`), route, tabel yang dibaca/ditulis, dependensi antar fitur, kompleksitas (S/M/L), risiko, dan **urutan migrasi** hasil topological sort. Auth dan shared kernel selalu di urutan pertama.

#### [NEW] `phase-0/adr-backlog.md` + `0.2-adr.prompt.md`

ADR yang **wajib** diputuskan sebelum fitur pertama:

| ADR | Isu |
|---|---|
| ADR-001 Auth transisi | Cookie domain bersama. Go menerbitkan session/token, Laravel diberi middleware validasi (atau sebaliknya). Termasuk CSRF untuk SPA |
| ADR-002 Password hash | Hash bcrypt `$2y$` milik Laravel bisa diverifikasi oleh `golang.org/x/crypto/bcrypt`. Tentukan cost dan kebijakan rehash |
| ADR-003 Laravel encryption | Kolom `encrypted` cast / `Crypt::` (AES-256-CBC + MAC, APP_KEY) butuh util Go yang kompatibel |
| ADR-004 API & error format | Envelope JSON, kode error, mapping error validasi (pengganti FormRequest) |
| ADR-005 Waktu & timezone | `created_at`/`updated_at`, timezone app vs DB, `parseTime=true&loc=` |
| ADR-006 Soft delete & timestamps | Pola wajib di query sqlc (`deleted_at IS NULL`) |
| ADR-007 Queue/Jobs/Mail | Go memakai mekanisme apa, dan berbagi antrean dengan Laravel atau tidak |
| ADR-008 File storage | Path/disk Laravel `storage` vs Go |
| ADR-009 Feature flag routing | Mekanisme switch dan rollback di proxy |
| ADR-010 Observability | Logging (slog), request ID, metric untuk membandingkan legacy vs baru |

#### [NEW] `phase-0/0.3-foundation.prompt.md`

Output yang dihasilkan:

- Monorepo skeleton.
- `backend/internal/platform/{config,db,httpx,auth,errors,logging,validation}`.
- Router chi dengan middleware standar.
- **Goose baseline**: `00001_baseline.sql` dari skema existing. Di DB production, baseline **ditandai sudah applied** (tidak dijalankan ulang). Di DB test, baseline dijalankan dari nol.
- `sqlc.yaml` dengan konfigurasi per domain.
- Vue shell (router, API client, auth store, layout).
- **Parity harness** (docker compose: MySQL + Laravel + Go + runner).
- CI: lint, test, sqlc diff, goose up/down, build FE, parity.

---

### Stage 1 — SPEC agent ("Legacy Archaeologist")

#### [NEW] `pipeline/stage-1-spec.prompt.md`

- **Input:** nama fitur + `feature-inventory.md` + ADR yang berlaku.
- **Aturan:** read-only. Semua klaim **wajib disertai bukti `file:line`**. Kode Laravel dianggap sumber kebenaran (termasuk bug-nya, dicatat sebagai `QUIRK-xxx`, bukan diam-diam diperbaiki). Hal yang ambigu masuk *Open Questions* untuk dijawab di gate H1.
- **Output:** `docs/migration/<feature>/legacy-spec.md` + `parity/scenarios/<feature>/*.yaml`.

#### [NEW] `templates/legacy-spec.md` — section wajib

1. Scope: In-Scope / Stub (dependensi yang belum migrasi) / Out-of-Scope
2. Entry points: route, method, middleware, nama route, view Blade
3. Flow langkah demi langkah (diagram sequence)
4. **Business rules** bernomor `BR-001…`, masing-masing dengan bukti `file:line`
5. Validasi (FormRequest/`validate()`), termasuk pesan error
6. Authorization (Policy/Gate/middleware)
7. Data: tabel dan kolom yang **dibaca/ditulis**, transaksi, fitur Eloquent (casts, mutators, observers, scopes, soft delete)
8. Side effects: event, job, mail, notification, cache, session, log, rate limit
9. Config/env yang dipakai
10. Edge case + `QUIRK-xxx`
11. **Skenario parity** `PS-001…` (Given/When/Then), dirujuk ke BR
12. Open questions

#### [NEW] `templates/parity-scenario.yaml`

```yaml
id: PS-003
feature: login
rules: [BR-002, BR-005]
given:
  sql: fixtures/login/user_active.sql
when:
  legacy: { method: POST, path: /login, form: { email: a@x.test, password: wrong }, csrf: true }
  new:    { method: POST, path: /api/v2/auth/login, json: { email: a@x.test, password: wrong } }
then:
  outcome: auth_failed            # dinormalisasi: legacy=redirect+flash error, new=401 envelope
  db:
    - query: "SELECT failed_attempts FROM users WHERE email='a@x.test'"
      equals_between_systems: true
```

---

### Stage 2 — IMPLEMENT agent

#### [NEW] `pipeline/stage-2-implement.prompt.md`

- **Input:** `legacy-spec.md` **yang sudah di-approve di H1** + conventions + ADR. Agent ini **tidak perlu** membaca ulang seluruh repo Laravel. Kalau spec dirasa kurang, agent **berhenti dan mengembalikan ke Stage 1**, bukan menebak.
- **Pekerjaan:**
  - Goose migration (kalau perlu, *additive only*)
  - Query sqlc di `backend/internal/<feature>/queries.sql` → `sqlc generate`
  - Lapisan repository → service (business rules) → handler chi
  - Halaman/komponen Vue + API client
  - Unit test (service), integration test (repository + handler dengan MySQL testcontainers), test Vue (Vitest)
  - Skenario parity hijau
- **Traceability:** setiap `BR-xxx` dipetakan ke fungsi dan ID test.
- **Git:** branch `feat/migrate-<feature>`, conventional commits, push, **Draft PR** pakai `templates/pr-description.md`.
- **Output:** `handoff.md` berisi commit SHA, PR URL, matriks BR → code → test, dan keputusan yang menyimpang dari spec.

---

### Stage 3 — QA agent (independen)

#### [NEW] `pipeline/stage-3-qa.prompt.md`

- **Isolasi konteks:** sesi/agent baru. Input hanya spec, PR diff, akses repo Laravel, dan handoff. Tidak mewarisi percakapan Stage 2.
- **Bagian A: Audit Spec (mengecek Agent 1).** QA membaca ulang kode Laravel secara mandiri dari entry point fitur, lalu mencari aturan, side effect, atau edge case yang terlewat. Kalau ada temuan kritis → `FAIL: SPEC` dan kerjaan kembali ke Stage 1.
- **Bagian B: Verifikasi otomatis (mengecek Agent 2):**

| Cek | Kriteria lolos |
|---|---|
| `go build ./...`, `go vet`, `golangci-lint run` | 0 error |
| `sqlc generate` lalu `git diff --exit-code` | Kode hasil generate tetap sinkron |
| `goose up` → `goose down` → `goose up` di DB baru | Berhasil, dan migration additive saja |
| `go test ./... -race -cover` | Lulus. Coverage service fitur ≥ 80% |
| Integration test (testcontainers MySQL) | Lulus |
| Parity runner untuk fitur ini | **100% skenario PS lolos** |
| `vue-tsc`, `eslint`, `vitest`, Playwright e2e (alur utama) | Lulus |
| Matriks traceability | Setiap BR punya kode **dan** test |

- **Bagian C: Code review** pakai rubrik: kebenaran terhadap BR, layering, penanganan error, transaksi, keamanan (authz, CSRF, rate limit, mass assignment, kebocoran data sensitif di response/log, secret), konsistensi konvensi, performa (N+1, index), keterbacaan.
- **Output:** `qa-report.md` dengan verdict **PASS / FAIL: IMPL / FAIL: SPEC**, temuan bertingkat (Blocker/Major/Minor/Nit) beserta `file:line`, hasil eksak semua command, dan nomor putaran (1–3).

---

### Stage 4 — DOCS agent

#### [NEW] `pipeline/stage-4-docs.prompt.md`

Output di `docs/migration/<feature>/`:

- `implementation.md`: arsitektur baru, endpoint `/api/v2`, halaman Vue, query sqlc, migration Goose, keputusan dan deviasi dari legacy (beserta alasannya)
- **Tabel mapping Legacy → Baru:** `app/Http/Controllers/Auth/LoginController.php:42` → `backend/internal/auth/service.go:Login`, dst.
- `checklist.md`: status per BR/PS, QA, gate H1/H2, flip proxy, monitoring, route Laravel deprecated
- Update `docs/migration/index.md` (status semua fitur)

Agent ini **tidak mengubah kode**, hanya dokumen. Setelah itu PR siap untuk gate H2.

---

### Orkestrasi & handoff

#### [NEW] `pipeline/orchestrator.md`

- State machine pipeline, aturan loop (maks 3), format eskalasi.
- Cara menjalankan di berbagai tool: satu sesi per stage (manual copy-paste prompt) atau agent induk yang memanggil subagent.
- **Aturan konteks:** setiap stage hanya menerima artefak yang tercantum di "Input", supaya hemat token dan tidak bias.

#### [NEW] `templates/handoff.md`

Format serah-terima standar: stage, status, artefak, SHA, open issues, instruksi untuk stage berikutnya.

---

## Open Questions

> [!IMPORTANT]
> **Terjawab:**
>
> 1. **Lokasi dan versi git playbook:** dijadikan repo GitHub **public** dan di-push lewat branch + PR.
> 2. **Bahasa dokumen:** prompt dan conventions untuk agent ditulis dalam **Bahasa Inggris**, sementara README, prinsip, dan orchestrator untuk manusia dalam **Bahasa Indonesia**.
>
> Hal seperti versi Laravel, paket auth (Breeze/Fortify/Sanctum), dan queue driver sengaja **tidak** ditanyakan sekarang. Semua itu jadi variabel yang diisi otomatis oleh Phase 0.1.

---

## Verification Plan

### Automated

- `npx markdownlint-cli2 "**/*.md"` untuk format markdown.
- `npx markdown-link-check` untuk memastikan link antar dokumen valid.
- Validasi YAML template parity: `python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" templates/parity-scenario.yaml`.
- Skrip cek konsistensi: setiap prompt Stage punya section wajib *Role / Input / Rules / Output / Definition of Done / Handoff*.

### Manual

- Lo review README + satu siklus prompt (Stage 1–4) dan memastikan alurnya sesuai keputusan di tabel atas.
- **Pilot (opsional, nanti):** jalankan Phase 0.1 + pipeline untuk fitur Login begitu repo Laravel tersedia. Hasil pilot dipakai untuk menyempurnakan template.
