# Panduan Setup Backend Supabase (PostgreSQL + PostGIS)

SpotWFC dapat berjalan langsung dengan data lokal Purwokerto tanpa kredensial Supabase. Ikuti panduan ini saat siap menghubungkan aplikasi ke database produksi gratis (*Supabase Free Tier*).

## 1. Buat Proyek Supabase
1. Daftar / login di https://supabase.com dan buat proyek baru (pilih region terdekat, misalnya **Singapore `ap-southeast-1`**).
2. Tunggu hingga database selesai dibuat.

## 2. Jalankan Migrasi SQL Berurutan
Buka menu **SQL Editor** di dashboard Supabase, lalu jalankan seluruh isi file SQL berikut **secara berurutan**:
1. [`supabase/migrations/20261225000001_initial_schema.sql`](../supabase/migrations/20261225000001_initial_schema.sql)  
   Membuat ekstensi PostGIS, tabel (`cafes`, `facilities`, `cafe_facilities`, `cafe_reports`, `city_requests`), index spasial `GIST`, trigger `updated_at`, kebijakan **Row-Level Security (RLS)**, dan bucket Storage `cafe-photos` (maks. 2 MB, JPG/PNG/WebP).
2. [`supabase/migrations/20261225000002_get_nearby_cafes_rpc.sql`](../supabase/migrations/20261225000002_get_nearby_cafes_rpc.sql)  
   Membuat fungsi spasial `public.get_nearby_cafes(...)` untuk query radius GPS dan filter WFC langsung di database.
3. [`supabase/migrations/20261225000003_submit_cafe_contribution_rpc.sql`](../supabase/migrations/20261225000003_submit_cafe_contribution_rpc.sql)  
   Membuat fungsi atomik `public.submit_cafe_contribution(...)` yang memaksa status `pending` untuk setiap kiriman komunitas.
4. *(Opsional namun disarankan)* [`supabase/seed.sql`](../supabase/seed.sql)  
   Mengisi 12 spot WFC nyata awal di Purwokerto agar direktori tidak kosong saat rilis awal.

## 3. Verifikasi Bucket Storage
Buka menu **Storage** dan pastikan bucket `cafe-photos` sudah berstatus **Public** (read publik, upload dibatasi `jpg/jpeg/png/webp`, maks. 2 MB).

## 4. Hubungkan Aplikasi Flutter ke Supabase
Ambil **Project URL** dan **Publishable / Anon Key** dari **Settings → API** (jangan pernah memakai `service_role` key di aplikasi mobile!).

### Menjalankan Lokal
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<YOUR_PUBLISHABLE_OR_ANON_KEY>
```

### Menghubungkan ke GitHub Actions (Build APK / AAB)
Buka repositori GitHub → **Settings → Secrets and variables → Actions**, lalu tambahkan:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## 5. Query SQL Moderasi Admin
Jalankan di **SQL Editor** Supabase untuk meninjau kontribusi masuk dan laporan perubahan:

```sql
-- Lihat antrean usulan kafe baru (status = pending)
SELECT id, name, city, address, min_price, outlet_status, wifi_speed, noise_level, created_at
FROM public.cafes
WHERE status = 'pending'
ORDER BY created_at ASC;

-- Setujui kafe agar tampil di aplikasi publik
UPDATE public.cafes
SET status = 'approved'
WHERE id = '<UUID_KAFE>';

-- Tolak usulan kafe
UPDATE public.cafes
SET status = 'rejected'
WHERE id = '<UUID_KAFE>';

-- Lihat laporan perubahan info yang belum diselesaikan
SELECT r.id, c.name, r.report_type, r.note, r.created_at
FROM public.cafe_reports r
JOIN public.cafes c ON c.id = r.cafe_id
WHERE r.is_resolved = FALSE
ORDER BY r.created_at DESC;

-- Tandai laporan selesai
UPDATE public.cafe_reports
SET is_resolved = TRUE
WHERE id = '<UUID_LAPORAN>';

-- Lihat permintaan kota baru terbanyak (validasi ekspansi)
SELECT lower(trim(city_name)) AS city, COUNT(*) AS request_count
FROM public.city_requests
GROUP BY lower(trim(city_name))
ORDER BY request_count DESC;
```
