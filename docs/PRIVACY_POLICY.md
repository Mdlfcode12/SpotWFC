# Kebijakan Privasi — SpotWFC

**Terakhir diperbarui:** 25 Desember 2026  
**Aplikasi:** SpotWFC (`com.spotwfc.app`)

SpotWFC adalah aplikasi *micro-utility* pencari spot *Work From Cafe (WFC)* yang dirancang dapat digunakan langsung tanpa akun (*no login required*). Dokumen ini menjelaskan data apa saja yang diakses, disimpan, dan dikirim saat Anda menggunakan aplikasi SpotWFC.

## 1. Data yang Tidak Kami Kumpulkan
- Kami **tidak** meminta registrasi akun, nama asli, alamat email, nomor telepon, maupun kata sandi.
- Kami **tidak** melacak lokasi Anda di latar belakang (*background location tracking*).
- Kami **tidak** menjual atau memperdagangkan data pribadi pengguna kepada pihak ketiga.

## 2. Izin & Data yang Digunakan
| Jenis Data | Tujuan Penggunaan | Penyimpanan |
|---|---|---|
| **Lokasi (Presisi / Perkiraan GPS)** | Menghitung jarak & mengurutkan kafe WFC terdekat saat aplikasi digunakan. Bersifat opsional; Anda tetap dapat memilih kota secara manual. | Koordinat terakhir disimpan lokal di perangkat (`SharedPreferences`) agar area pencarian tetap konsisten. |
| **Bookmark & Preferensi Lokal** | Menyimpan daftar kafe favorit dan status onboarding izin lokasi. | Lokal di perangkat (`SharedPreferences`). |
| **Kontribusi Spot & Foto (Opsional)** | Jika Anda secara sukarela mengirim usulan spot kafe baru (nama, alamat, koordinat, fasilitas, maks. 3 foto terkompresi) atau laporan perubahan info. | Dikirim ke backend Supabase (status awal `pending` untuk moderasi) atau diantrekan lokal saat offline. |
| **Permintaan Kota Baru (Opsional)** | Mencatat nama kota, provinsi, dan catatan area bila Anda mengusulkan kota ekspansi baru. | Dikirim ke backend Supabase atau diantrekan lokal saat offline. |

## 3. Layanan Pihak Ketiga
- **Supabase (PostgreSQL + PostGIS + Storage):** Digunakan untuk membaca direktori spot WFC terverifikasi serta menerima kiriman kontribusi/laporan pengguna saat terhubung ke server produksi.
- **OpenStreetMap & CARTO Voyager Tiles:** Digunakan untuk menampilkan peta interaktif tanpa SDK berbayar. Permintaan tile peta mengirimkan metadata jaringan standar (seperti alamat IP) ke penyedia tile.
- **Google Maps (Tautan Eksternal):** Tombol *"Rute via Google Maps"* membuka tautan eksternal HTTPS ke aplikasi Google Maps atau browser perangkat Anda.

## 4. Keamanan Data
- Seluruh komunikasi jaringan aplikasi diwajibkan menggunakan **HTTPS** (`cleartextTrafficPermitted="false"` pada konfigurasi keamanan jaringan Android).
- Tidak ada kredensial rahasia administrator yang disimpan di dalam kode aplikasi.
- Setiap kontribusi spot baru wajib melewati tahap moderasi (`pending`) sebelum ditampilkan ke pengguna lain.

## 5. Kontrol Pengguna & Penghapusan Data
- Anda dapat mencabut izin lokasi kapan saja melalui **Pengaturan Perangkat → Aplikasi → SpotWFC → Izin**.
- Anda dapat menghapus seluruh data lokal (bookmark, koordinat terakhir, riwayat usulan lokal) dengan menghapus data aplikasi atau mencopot pemasangan SpotWFC.
- Untuk meminta penghapusan data kontribusi atau foto yang telah dikirim ke server, hubungi pengembang melalui repositori proyek atau email pengembang yang tercantum di halaman Google Play Store.

---

## English Summary (For Google Play Data Safety Reference)
- **Account / Login:** None required.
- **Location:** Optional foreground-only approximate/precise location (`ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`) used solely to find nearby WFC cafes. Not tracked in background.
- **Local Storage:** Bookmarks and last selected city/GPS position are stored locally on-device (`SharedPreferences`).
- **User-Submitted Content:** Optional community cafe submissions, compressed photos (max 3), change reports, and city requests are sent to Supabase over HTTPS for moderation (`pending`).
- **Data Sharing / Sale:** No personal data is sold or shared for advertising.
