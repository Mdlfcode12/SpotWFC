# SpotWFC — Aplikasi Pencari Spot WFC (MVP Android)

Aplikasi mobile *micro-utility* pencari spot **Work From Cafe (WFC)** hyper-local untuk pekerja remote, freelancer, dan mahasiswa di Indonesia.

- **Instan tanpa login (*frictionless*)**
- **Filter teknis terstruktur:** status colokan listrik, kecepatan Wi-Fi, suasana/akustik, harga minuman termurah, dan fasilitas pendukung (AC indoor, musala, parkir mobil, area merokok, buka 24 jam)
- **Offline-first:** bookmark lokal & snapshot data kafe tersimpan di perangkat
- **Crowdsourcing terkurasi:** formulir usulan kafe baru & laporan perubahan yang masuk antrean moderasi (`pending`)
- **Hemat biaya:** peta OpenStreetMap / CARTO Voyager (`flutter_map`) tanpa biaya API key Google Maps SDK; navigasi melalui *deep-link* ke aplikasi Google Maps

## Arsitektur Proyek (Feature-First Clean Architecture)

```text
lib/
├── core/                  # Config, theme, warna, pure-Dart utils, reusable widgets & launcher
├── presentation/          # MainShellScreen (3 tab: Eksplorasi, Tersimpan, Kontribusi)
└── features/
    ├── explore/           # domain (pure Dart) · data (Supabase + 12 seed nyata Purwokerto) · presentation (List/Map/Filter/Detail)
    ├── bookmarks/         # domain · data (SharedPreferences + cache snapshot Cafe) · presentation
    └── contribute/        # domain (validasi + URL parser) · data (image_picker + Storage/RPC) · presentation
```

- Layer `domain/` dan `core/utils/` dijaga **100% pure Dart** tanpa impor `package:flutter`.
- State management menggunakan **Riverpod** (`flutter_riverpod`).
- Backend menggunakan **Supabase (PostgreSQL + PostGIS + Storage)** dengan fallback otomatis ke 12 spot nyata Purwokerto apabila `--dart-define` Supabase belum diisi atau perangkat sedang offline.

## Menjalankan Aplikasi Secara Lokal

### Mode Lokal / Offline (Tanpa Setup Supabase)
```bash
flutter pub get
flutter run
```

### Mode Supabase Live
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<YOUR_PUBLISHABLE_OR_ANON_KEY>
```

Lihat panduan lengkap setup database di [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

## Pemeriksaan Kualitas & Pengujian

```bash
dart format --set-exit-if-changed lib test
dart analyze --fatal-infos
flutter test --coverage
```

## Build Android APK / AAB (GitHub Actions)

Repositori sudah dilengkapi workflow [`.github/workflows/android-apk.yml`](.github/workflows/android-apk.yml) yang memverifikasi boundary pure-Dart, format, analyzer, test, serta membangun artifact `apk` (otomatis setiap push ke `main`) atau `aab` terobfuskasi (lewat `workflow_dispatch`).

## Dokumentasi Produksi
- [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) — Kebijakan Privasi & referensi Data Safety Play Store
- [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md) — Setup PostgreSQL/PostGIS, RLS, Storage, & query moderasi admin
- [docs/PLAY_STORE_RELEASE_CHECKLIST.md](docs/PLAY_STORE_RELEASE_CHECKLIST.md) — Checklist rilis 5 fase Google Play Store
- [supabase/](supabase/) — Migrasi SQL & seed 12 spot nyata Purwokerto
