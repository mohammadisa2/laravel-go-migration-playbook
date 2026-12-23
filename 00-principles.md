# 00 — Prinsip Global

Aturan ini **berlaku untuk semua agent dan semua stage**. Kalau ada konflik, dokumen ini menang atas prompt stage.

## 1. Strategi migrasi

- **Strangler Fig**: Laravel dan Go berjalan bersamaan. Reverse proxy mengarahkan route per fitur (feature flag), sehingga rollback cukup dengan membalikkan flag.
- **Database dipakai bersama**. Selama transisi, Go membaca dan menulis DB MySQL yang sama dengan Laravel.
- **Redesign skema ditunda** sampai semua fitur sudah pindah dan Laravel dimatikan.
- **Laravel migrations dibekukan.** Semua perubahan skema hanya lewat **Goose** dan wajib **additive**:
  - ✅ boleh: tambah tabel, tambah kolom nullable/berdefault, tambah index
  - ❌ dilarang: drop/rename tabel atau kolom, ubah tipe yang mempersempit, ubah semantik kolom yang masih dipakai Laravel
- **API boleh didesain ulang** (`/api/v2/...`, JSON). Yang wajib sama adalah **perilaku bisnis dan efek ke data**, bukan bentuk HTTP-nya.

## 2. Sumber kebenaran

1. **Kode Laravel adalah sumber kebenaran perilaku**, termasuk bug-nya. Bug dicatat sebagai `QUIRK-xxx` di Legacy Spec, lalu diputuskan manusia di gate H1: *preserve* atau *fix*.
2. **Legacy Spec yang sudah di-approve (H1) adalah kontrak.** Implementer tidak menebak. Kalau spec kurang, kerjaan dikembalikan ke Stage 1.
3. Setiap klaim tentang sistem lama **wajib punya bukti `file:line`**.

## 3. Traceability

- Business rule: `BR-001`, `BR-002`, ...
- Skenario parity: `PS-001`, ...
- Quirk / bug legacy: `QUIRK-001`, ...
- Open question: `OQ-001`, ...
- Rantai yang harus utuh: **BR → bukti legacy (`file:line`) → kode Go/Vue → test ID → skenario PS**.

## 4. Isolasi konteks antar agent

- Tiap stage berjalan di **sesi agent terpisah** dan hanya menerima input yang tercantum di prompt-nya.
- **QA (Stage 3) tidak pernah mewarisi percakapan Stage 2.**
- Serah terima antar stage hanya lewat file artefak (`handoff.md`, `legacy-spec.md`, PR).

## 5. Human gates

| Gate | Kapan | Yang diputuskan manusia |
|---|---|---|
| **H1** | Setelah Stage 1 | Spec lengkap? Jawaban `OQ-xxx`, keputusan `QUIRK-xxx` (preserve/fix), scope & stub |
| **H2** | Setelah Stage 4 | Approve dan merge PR, jadwal flip route |

## 6. Loop & eskalasi

- QA → Implement: **maksimal 3 putaran**. Lebih dari itu, pipeline berhenti dan agent menulis blocker report untuk manusia.
- QA → Spec (`FAIL: SPEC`): spec diperbarui lalu **kembali melewati H1** (cukup approve delta).

## 7. Git

- **1 fitur = 1 branch = 1 PR**: `feat/migrate-{{FEATURE_SLUG}}`.
- Tidak boleh push langsung ke `main`. Merge hanya setelah QA PASS + H2.
- Detail: [`conventions/git-pr.md`](conventions/git-pr.md).

## 8. Keamanan

- Jangan pernah commit `.env`, `APP_KEY`, kredensial DB, atau dump data produksi.
- Fixture test pakai data sintetis.
- Data sensitif (password, token, PII) tidak boleh muncul di log maupun response.

## 9. Definition of Done untuk satu fitur

- [ ] Legacy Spec approved (H1)
- [ ] Semua BR punya implementasi + test
- [ ] 100% skenario parity PASS
- [ ] QA report: **PASS**
- [ ] Dokumentasi lengkap (implementation, checklist, mapping legacy → baru)
- [ ] PR merged (H2)
- [ ] Route di-flip ke Go/Vue, dimonitor, route Laravel ditandai deprecated
