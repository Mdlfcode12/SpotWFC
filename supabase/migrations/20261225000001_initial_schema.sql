-- SpotWFC MVP — Initial Database Schema (PostgreSQL + PostGIS)
-- Includes tables, indexes, updated_at trigger, RLS policies, and Storage bucket setup.

CREATE EXTENSION IF NOT EXISTS postgis SCHEMA extensions;

-- Helper trigger function for updated_at columns
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- 1. Primary table: cafes
CREATE TABLE public.cafes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL CHECK (char_length(trim(name)) >= 2),
  address TEXT NOT NULL CHECK (char_length(trim(address)) >= 5),
  city TEXT NOT NULL DEFAULT 'Purwokerto' CHECK (char_length(trim(city)) >= 2),
  location GEOGRAPHY(POINT, 4326) NOT NULL,
  google_maps_url TEXT CHECK (
    google_maps_url IS NULL
    OR google_maps_url ~* '^https://(maps\.app\.goo\.gl|goo\.gl/maps|(www\.)?google\.[a-z.]+/maps)'
  ),
  min_price INT NOT NULL DEFAULT 20000 CHECK (min_price >= 0),
  outlet_status TEXT NOT NULL CHECK (outlet_status IN ('banyak', 'terbatas', 'tidak_ada')),
  wifi_speed TEXT NOT NULL CHECK (wifi_speed IN ('kencang', 'standar', 'lemot')),
  noise_level TEXT NOT NULL CHECK (noise_level IN ('tenang', 'sedang', 'ramai')),
  opening_hours JSONB NOT NULL DEFAULT '{
    "senin": "08:00-22:00",
    "selasa": "08:00-22:00",
    "rabu": "08:00-22:00",
    "kamis": "08:00-22:00",
    "jumat": "08:00-22:00",
    "sabtu": "08:00-22:00",
    "minggu": "08:00-22:00"
  }'::jsonb,
  photos TEXT[] NOT NULL DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cafes_location ON public.cafes USING GIST (location);
CREATE INDEX idx_cafes_status_city ON public.cafes (status, city);

CREATE TRIGGER trg_cafes_set_updated_at
  BEFORE UPDATE ON public.cafes
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 2. Master facilities table
CREATE TABLE public.facilities (
  id SERIAL PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  label TEXT NOT NULL
);

INSERT INTO public.facilities (slug, label) VALUES
  ('ac_indoor', 'AC Indoor'),
  ('musala', 'Musala'),
  ('parkir_mobil', 'Parkir Mobil'),
  ('smoking_area', 'Area Merokok'),
  ('open_24h', 'Buka 24 Jam')
ON CONFLICT (slug) DO NOTHING;

-- 3. Join table: cafes <-> facilities
CREATE TABLE public.cafe_facilities (
  cafe_id UUID NOT NULL REFERENCES public.cafes(id) ON DELETE CASCADE,
  facility_id INT NOT NULL REFERENCES public.facilities(id) ON DELETE CASCADE,
  PRIMARY KEY (cafe_id, facility_id)
);

CREATE INDEX idx_cafe_facilities_facility_id ON public.cafe_facilities (facility_id);

-- 4. Community change reports
CREATE TABLE public.cafe_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cafe_id UUID NOT NULL REFERENCES public.cafes(id) ON DELETE CASCADE,
  report_type TEXT NOT NULL CHECK (
    report_type IN ('tutup_permanen', 'wifi_bermasalah', 'info_salah', 'lainnya')
  ),
  note TEXT,
  is_resolved BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cafe_reports_cafe_id ON public.cafe_reports (cafe_id);

-- 5. Expansion validation table: city requests (PRD Section 8)
CREATE TABLE public.city_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  city_name TEXT NOT NULL CHECK (char_length(trim(city_name)) >= 2),
  province TEXT,
  note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Row Level Security (RLS)
ALTER TABLE public.cafes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cafe_facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cafe_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.city_requests ENABLE ROW LEVEL SECURITY;

-- Cafes: public can read approved entries, insert only as pending
CREATE POLICY "Public read approved cafes"
  ON public.cafes
  FOR SELECT
  USING (status = 'approved');

CREATE POLICY "Public insert pending cafes"
  ON public.cafes
  FOR INSERT
  WITH CHECK (status = 'pending');

-- Facilities: read-only reference table
CREATE POLICY "Public read facilities"
  ON public.facilities
  FOR SELECT
  USING (true);

-- Cafe facilities: public read all linked to approved cafes; public insert only for pending cafes
CREATE POLICY "Public read cafe_facilities"
  ON public.cafe_facilities
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.cafes c
      WHERE c.id = cafe_facilities.cafe_id
        AND c.status = 'approved'
    )
  );

CREATE POLICY "Public insert cafe_facilities for pending cafes"
  ON public.cafe_facilities
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.cafes c
      WHERE c.id = cafe_facilities.cafe_id
        AND c.status = 'pending'
    )
  );

-- Cafe reports: public insert only for approved cafes with is_resolved = false
CREATE POLICY "Public insert reports for approved cafes"
  ON public.cafe_reports
  FOR INSERT
  WITH CHECK (
    is_resolved = FALSE
    AND EXISTS (
      SELECT 1
      FROM public.cafes c
      WHERE c.id = cafe_reports.cafe_id
        AND c.status = 'approved'
    )
  );

-- City requests: public insert with minimum city name length
CREATE POLICY "Public insert city_requests"
  ON public.city_requests
  FOR INSERT
  WITH CHECK (char_length(trim(city_name)) >= 2);

-- 7. Supabase Storage bucket for compressed cafe photos (max 2MB, JPEG/PNG/WebP)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'cafe-photos',
  'cafe-photos',
  TRUE,
  2097152,
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE
SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

CREATE POLICY "Public read cafe-photos"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'cafe-photos');

CREATE POLICY "Public upload cafe-photos"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'cafe-photos'
    AND lower(storage.extension(name)) IN ('jpg', 'jpeg', 'png', 'webp')
  );
