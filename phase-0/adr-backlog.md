# ADR Backlog (wajib sebelum fitur pertama)

ADR = *Architecture Decision Record*. Keputusan di bawah ini **memengaruhi semua fitur**, jadi diputuskan **sekali** di Phase 0.2, ditulis di `docs/adr/NNN-<slug>.md` (template: [`templates/adr.md`](../templates/adr.md)), lalu di-approve manusia.

| ADR | Topik | Pertanyaan kunci | Opsi umum |
|---|---|---|---|
| **ADR-001** | Auth lintas sistem selama transisi | Bagaimana user yang login di SPA/Go tetap dikenali di halaman Blade Laravel, dan sebaliknya? CSRF untuk SPA? | (a) Go menerbitkan session cookie (domain sama), Laravel diberi middleware/guard custom yang memvalidasinya via tabel session bersama; (b) Go membaca session Laravel (decrypt cookie pakai `APP_KEY` + baca session store); (c) token di cookie HttpOnly + guard Laravel custom |
| **ADR-002** | Password hashing | Apakah hash `$2y$` Laravel bisa diverifikasi Go? Cost? Rehash? | `x/crypto/bcrypt` bisa memverifikasi `$2y$`. Tentukan cost (samakan dengan `config/hashing.php`) dan kebijakan rehash saat login. Cek apakah ada Argon2 |
| **ADR-003** | Laravel encryption | Ada kolom `encrypted` cast / `Crypt::encryptString`? | Util Go kompatibel (AES-256-CBC + HMAC-SHA256, payload base64 JSON `iv/value/mac/tag`, `APP_KEY` dengan prefix `base64:`), plus dukungan `APP_PREVIOUS_KEYS` |
| **ADR-004** | API & error format | Envelope, kode error, pesan validasi | Lihat [`conventions/api.md`](../conventions/api.md) |
| **ADR-005** | Waktu & timezone | `config('app.timezone')`, timezone sesi MySQL, cara Eloquent mengisi timestamps | DSN `loc=`, `Clock` injectable, format response |
| **ADR-006** | Soft delete, global scope, multi-tenancy | Tabel mana yang memakai `SoftDeletes` atau global scope? | Pola query sqlc wajib + checklist di spec |
| **ADR-007** | Queue, jobs, mail, notifications | Go mengirim email/job sendiri atau mendelegasikan ke Laravel? | (a) Go menulis ke tabel `jobs`/Redis dengan payload format Laravel; (b) Go punya worker sendiri; (c) outbox table yang dikonsumsi salah satu sistem |
| **ADR-008** | File storage | Disk Laravel (`local`, `public`, `s3`), path, URL signing | Go memakai bucket/path yang sama, dan helper URL dibuat kompatibel |
| **ADR-009** | Feature-flag routing & rollback | Bagaimana route dipindah dari Laravel ke Go/SPA dan dikembalikan? | Nginx/Caddy map + file flag, atau gateway dengan config dinamis. SLA rollback < 5 menit |
| **ADR-010** | Observability | Bagaimana membandingkan legacy vs baru di produksi? | `slog` JSON + request ID, metrik per route (latency, error rate), dashboard perbandingan |
| **ADR-011** | Cache & rate limit | Laravel `RateLimiter`/`throttle`, cache key bersama? | Store bersama (Redis) dengan key yang kompatibel, atau dipisah per sistem |
| **ADR-012** | Authorization model | Policy/Gate/Spatie permission | Port ke Go `platform/auth` dengan tabel role/permission yang sama |

> Tambahkan ADR baru kapan pun Stage 1 menemukan keputusan lintas fitur yang belum tercakup. Jangan memutuskannya diam-diam di dalam satu PR fitur.
