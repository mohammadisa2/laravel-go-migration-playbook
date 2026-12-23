# Orchestrator — Cara Menjalankan Pipeline per Fitur

Dokumen ini untuk **manusia** (atau agent induk) yang menjalankan pipeline.

## State machine

```mermaid
stateDiagram-v2
    [*] --> SPEC
    SPEC --> H1_REVIEW: READY_FOR_H1
    H1_REVIEW --> SPEC: revisi
    H1_REVIEW --> IMPLEMENT: approved
    IMPLEMENT --> SPEC: BLOCKED_SPEC
    IMPLEMENT --> QA: READY_FOR_QA
    QA --> IMPLEMENT: FAIL_IMPL (round < 3)
    QA --> SPEC: FAIL_SPEC
    QA --> ESCALATE: FAIL round 3
    QA --> DOCS: PASS
    DOCS --> H2_REVIEW: READY_FOR_H2
    H2_REVIEW --> ROLLOUT: merged
    ROLLOUT --> DONE: flag on + monitoring OK
    ROLLOUT --> ROLLBACK: anomaly
    ROLLBACK --> IMPLEMENT: fix/...
    ESCALATE --> [*]
    DONE --> [*]
```

Status terkini selalu tercatat di `docs/migration/<feature>/handoff.md` dan `docs/migration/index.md`.

## Langkah eksekusi

| # | Aksi | Prompt | Sesi | Siapa |
|---|---|---|---|---|
| 1 | Reverse-engineer fitur | [`stage-1-spec.prompt.md`](stage-1-spec.prompt.md) | baru | Agent |
| 2 | **Gate H1**: review spec, jawab `OQ`, putuskan `QUIRK` (tulis langsung di spec bagian *H1 Decisions*) | — | — | Manusia |
| 3 | Implementasi + Draft PR | [`stage-2-implement.prompt.md`](stage-2-implement.prompt.md) | baru | Agent |
| 4 | QA independen | [`stage-3-qa.prompt.md`](stage-3-qa.prompt.md) | **baru, wajib** | Agent |
| 5 | Loop sesuai verdict (lihat tabel di bawah) | — | — | Orchestrator |
| 6 | Dokumentasi | [`stage-4-docs.prompt.md`](stage-4-docs.prompt.md) | baru | Agent |
| 7 | **Gate H2**: review dan merge PR | — | — | Manusia |
| 8 | Rollout: flip flag di proxy → monitor (mis. 24–72 jam) → tandai route Laravel deprecated | — | — | Manusia / ops |

### Routing verdict QA

| Verdict | Aksi berikutnya |
|---|---|
| `PASS` | Stage 4 |
| `FAIL_IMPL`, round 1–2 | Stage 2 dengan `{{QA_ROUND}}` = round + 1, sertakan `qa-report.md` |
| `FAIL_IMPL`, round 3 | **ESCALATE**: berhenti, manusia membaca blocker report |
| `FAIL_SPEC` | Stage 1 (mode revisi, input `qa-report.md`), lalu H1 untuk delta, lalu Stage 2 |

> Counter round QA **tidak di-reset** oleh `FAIL_SPEC`, supaya loop tidak bisa berjalan tanpa batas. Manusia boleh me-reset counter secara eksplisit di H1.

## Aturan konteks (penting)

- **Satu stage = satu sesi agent baru.** Jangan melanjutkan Stage 3 di sesi Stage 2.
- Berikan hanya input yang tercantum di bagian *Inputs* prompt. Artefak (spec, handoff, PR) adalah satu-satunya jalur komunikasi antar stage.
- Kalau tool mendukung model berbeda, pakai model/vendor **berbeda** untuk QA dibanding Implement. Ini mengurangi bias yang sama.

## Cara menjalankan di berbagai tool

### Manual (semua tool)

1. Buka sesi agent baru dengan workspace yang punya akses ke `{{LEGACY_REPO}}` dan `{{NEW_REPO}}`.
2. Salin isi prompt stage (bagian di bawah garis `---`), lalu ganti placeholder.
3. Tambahkan satu baris: `Read docs/playbook/00-principles.md and the referenced conventions before starting.`

### Agent induk + subagent (Antigravity, Claude Code, dll.)

Agent induk hanya berperan sebagai orchestrator: membaca `handoff.md`, memilih stage berikutnya, lalu memanggil **subagent baru** dengan prompt stage tersebut. Agent induk **tidak** mengerjakan stage sendiri dan berhenti di setiap gate H1/H2.

Contoh prompt untuk agent induk:

```text
You orchestrate the migration pipeline for feature {{FEATURE_ID}} ({{FEATURE_SLUG}}).
Follow docs/playbook/pipeline/orchestrator.md exactly.
For each stage, spawn a NEW subagent with the stage prompt file, placeholders filled.
After each stage, read docs/migration/{{FEATURE_SLUG}}/handoff.md and route by status.
Stop and ask me at H1 and H2, on BLOCKED_SPEC, and on ESCALATE.
Never perform stage work yourself.
```

### CLI headless (opsional)

Kalau tool mendukung mode non-interaktif (mis. `claude -p`, `codex exec`, `gemini -p`), setiap stage bisa dijalankan sebagai satu perintah. Status dibaca dari `handoff.md`. Gate H1/H2 tetap manual.

## Format eskalasi

Saat `ESCALATE`, QA menulis di `qa-report.md` bagian *Escalation*: ringkasan 3 putaran, temuan yang terus berulang, hipotesis akar masalah (spec? ADR? platform?), dan opsi keputusan untuk manusia.

## Checklist harian orchestrator

- [ ] `docs/migration/index.md` mencerminkan status nyata
- [ ] Tidak ada fitur yang tertahan di gate lebih dari 2 hari
- [ ] ADR baru yang ditemukan Stage 1 sudah di-review
- [ ] Fitur yang sudah di-flip sudah lewat jendela monitoring, dan route Laravel-nya ditandai deprecated
