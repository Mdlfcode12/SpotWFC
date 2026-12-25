# Checklist Rilis Google Play Store — SpotWFC (MVP Android)

Mengacu pada **PRD Bagian 9**, berikut checklist operasional 5 fase untuk merilis `com.spotwfc.app` ke Google Play Store.

---

## Fase 1: Akun & Administrasi
- [ ] Daftar akun resmi **Google Play Console** (\$25 sekali bayar).
- [ ] Selesaikan verifikasi identitas pengembang (KTP/SIM) dan profil pembayaran.
- [ ] Pastikan akun berstatus terverifikasi penuh tanpa peringatan administratif.

## Fase 2: Build, Signing & Teknis (Flutter)
- [x] `applicationId` & `namespace` telah diset ke `com.spotwfc.app` di `android/app/build.gradle.kts` (dapat diubah sebelum upload pertama jika diinginkan).
- [x] Konfigurasi signing kondisional (`android/key.properties`) & R8/ProGuard (`android/app/proguard-rules.pro`) sudah disiapkan.
- [x] Keamanan jaringan HTTPS-only (`network_security_config.xml`) dan `<queries>` intent Google Maps sudah dikonfigurasi.
- [ ] Buat **Upload Keystore (`.jks`)** dan simpan cadangannya di tempat aman (cloud pribadi terenkripsi / password manager):
  ```bash
  keytool -genkey -v -keystore upload-keystore.jks \
    -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  ```
- [ ] Untuk build lokal: salin `android/key.properties.example` → `android/key.properties` dan isi kredensial keystore (jangan pernah di-commit ke Git).
- [ ] Untuk build **`.aab`** lewat GitHub Actions: tambahkan 4 GitHub Secrets:
  - `ANDROID_KEYSTORE_BASE64` (hasil base64 dari `upload-keystore.jks`)
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_ALIAS` (`upload`)
  - `ANDROID_KEY_PASSWORD`
  Lalu jalankan workflow **Build Android Release** via `workflow_dispatch` dengan `artifact_type: aab`.
- [ ] Atau build lokal (jika Android SDK terpasang):
  ```bash
  flutter build appbundle --release \
    --obfuscate --split-debug-info=build/debug-info \
    --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co \
    --dart-define=SUPABASE_ANON_KEY=<KEY>
  ```
- [ ] Uji instalasi `.aab` / `.apk` release pada perangkat Android fisik (uji GPS presisi tinggi, peta, detail, bookmark offline, rute Google Maps, dan form kontribusi).

## Fase 3: Aset & Kebijakan Toko
- [ ] Siapkan **App Icon** `512 × 512 px` (PNG, tanpa transparansi).
- [ ] Siapkan **Feature Graphic** `1024 × 500 px` (PNG/JPEG).
- [ ] Ambil **2–4 screenshot** layar utama (Eksplorasi Daftar, Eksplorasi Peta, Detail Spot WFC, Kontribusi).
- [ ] Publikasikan [`docs/PRIVACY_POLICY.md`](PRIVACY_POLICY.md) ke URL HTTPS publik (mis. GitHub Pages / Notion / web pribadi) dan masukkan URL tersebut di Play Console.
- [ ] Lengkapi kuesioner **App Content**:
  - **Data Safety:** Lokasi opsional saat aplikasi dipakai (approximate & precise), tidak ada akun/login, foto/teks hanya jika pengguna mengirim kontribusi, seluruh transfer terenkripsi HTTPS.
  - **Target Audience & Rating Konten:** Umum (semua usia / 13+).
  - **Ads:** Sesuaikan apakah Google AdMob sudah diaktifkan atau belum pada v1.0.

## Fase 4: Closed Testing (Syarat Akun Personal Baru)
- [ ] Upload berkas `app-release.aab` ke jalur **Closed Testing**.
- [ ] Rekrut **15–20 akun Google tester** (cadangan agar aman memenuhi syarat minimal **12 tester aktif**).
- [ ] Pastikan minimal 12 tester melakukan *opt-in* dan aktif menggunakan aplikasi selama **14 hari berturut-turut**.
- [ ] Terbitkan minimal 1 pembaruan versi (ubah `version: 1.0.0+1` → `1.0.1+2` di `pubspec.yaml`) berdasarkan masukan tester.

## Fase 5: Pengajuan ke Jalur Production
- [ ] Kirim formulir **Apply for Production** dengan ringkasan evaluasi Closed Testing & perbaikan yang dilakukan.
- [ ] Pantau hasil peninjauan Google Play (estimasi 1–7 hari kerja).
- [ ] Setelah disetujui, publikasikan **SpotWFC** ke jalur Production.
