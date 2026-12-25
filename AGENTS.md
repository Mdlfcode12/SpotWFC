# AGENTS.md — Aplikasi Pencari Spot WFC (MVP Android)

## Ringkasan Proyek

Aplikasi mobile **micro-utility** pencari spot **Work From Cafe (WFC)** hyper-local untuk pekerja remote, freelancer, dan mahasiswa di Indonesia.

- **Sumber spesifikasi**: `PRD - Aplikasi Pencari Spot WFC (MVP Android).docx` (MVP v1.0)
- **Prinsip utama**: Instan tanpa login (*frictionless*), ringan, *offline-first* untuk bookmark lokal, filter teknis terstruktur (colokan listrik, kecepatan Wi-Fi, suasana/akustik, harga minimum, fasilitas pendukung).
- **Di luar ruang lingkup MVP**: Login/registrasi/OAuth, navigasi turn-by-turn di dalam aplikasi (gunakan *deep-link intent* ke Google Maps), komentar bebas/chat/jejaring sosial.

## Tech Stack

| Layer | Teknologi | Catatan |
|---|---|---|
| Mobile Client | **Flutter (Dart)** | Target Android (Google Play Store), Material Design |
| Backend & DB | **Supabase (PostgreSQL + PostGIS)** | Query radius koordinat spasial langsung di database |
| Peta | **OpenStreetMap (`flutter_map`)** | Menghindari biaya Google Maps SDK / Static Map API |
| Storage Foto | **Cloudflare R2 / Supabase Storage** | Kompres foto di sisi klien sebelum upload (maks. 3 foto) |
| Penyimpanan Lokal | **Local Storage (offline-first)** | Bookmark/spot tersimpan tanpa akun |

## Arsitektur & Konvensi Kode

- **Pemisahan Layer Ketat**:
  - `presentation` (UI widget, screen, state management) tidak boleh memanggil client Supabase/HTTP/storage secara langsung.
  - `domain` (entity, value object, repository interface) tetap *pure Dart* tanpa impor `flutter`.
  - `data` (DTO, remote/local datasource, implementasi repository) menangani mapping ke/dari domain entity.
- **Dart / Flutter**:
  - Gunakan null safety ketat (hindari `!` bang operator dan `late` yang tidak perlu).
  - Gunakan `const` constructor, `final` untuk variabel lokal, dan immutable state (`copyWith` / sealed class Dart 3+).
  - Pastikan `context.mounted` dicek setelah `await` sebelum memakai `BuildContext`, dan selalu `dispose()` controller/subscription/timer.
  - Jalankan `dart format .`, `dart analyze --fatal-infos`, dan `flutter test` sebelum menyelesaikan perubahan kode.
- **Supabase / PostGIS**:
  - Aktifkan Row-Level Security (RLS) pada setiap tabel yang terekspos API.
  - Entri kontribusi komunitas wajib masuk status `pending` sebelum dipublikasikan (`approved`).
  - Validasi koordinat, URL Google Maps, dan input formulir sebelum disimpan; jangan hardcode secret/key di source Dart.

## Konfigurasi ECC (Antigravity 2.0)

Repository ini menggunakan **ECC v2.2.3** yang disesuaikan untuk Antigravity 2.0 di folder `.agents/`:

- **Rules (`.agents/rules/`)**:
  - `common-*.md` (`trigger: always_on`): standar coding, review, testing, security, workflow, git, dan orkestrasi subagent.
  - `dart-*.md` (`trigger: glob`): aktif otomatis saat mengedit `*.dart`, `pubspec.yaml`, atau `analysis_options.yaml`.
  - Rule bahasa lain tetap tersimpan dengan `trigger: glob` sehingga tidak membebani konteks kecuali file bahasa tersebut disentuh.
- **Skills (`.agents/skills/`)**:
  - Workflow inti ECC (TDD, perencanaan, code review, verification loop, git workflow, dsb.) serta command yang sudah dimigrasi dari `.agents/workflows/` ke format modern `SKILL.md` (`/<nama-skill>`).
  - Skill khusus stack proyek: `dart-flutter-patterns`, `flutter-dart-code-review`, `android-clean-architecture`, `postgres-patterns`, `database-migrations`, `security-review`, `api-design`.
- **Subagents (`.agents/plugins/ecc/agents/`)**:
  - 72 subagent ECC yang diadaptasi ke skema Antigravity 2.0 (`subagent: true`, `mainAgent: false`, nama tool native). Subagent utama untuk proyek ini: `flutter-reviewer`, `dart-build-resolver`, `database-reviewer`, `architect`, `planner`, `tdd-guide`, `code-reviewer`, `security-reviewer`.
- **Lifecycle Hooks (`.agents/hooks.json`)**:
  - Terintegrasi ke `scripts/hooks/antigravity-hook-bridge.js` dengan profil `standard` (`.agents/ecc/setup.json`).
- **Memory MCP (`.agents/mcp_config.json`)**:
  - Server lokal `ecc-memory` (`scripts/memory-mcp.mjs`).
