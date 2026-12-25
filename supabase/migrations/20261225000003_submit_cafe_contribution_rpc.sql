-- SpotWFC MVP — Atomic Cafe Contribution RPC (Crowdsourcing)
-- Inserts a new cafe with status forced to 'pending' and links facilities in a
-- single transaction to avoid RLS INSERT ... RETURNING issues and prevent
-- status spoofing.

CREATE OR REPLACE FUNCTION public.submit_cafe_contribution(
  cafe_name TEXT,
  cafe_address TEXT,
  cafe_city TEXT,
  cafe_lat DOUBLE PRECISION,
  cafe_lng DOUBLE PRECISION,
  cafe_google_maps_url TEXT DEFAULT NULL,
  cafe_min_price INT DEFAULT 20000,
  cafe_outlet_status TEXT DEFAULT 'terbatas',
  cafe_wifi_speed TEXT DEFAULT 'standar',
  cafe_noise_level TEXT DEFAULT 'sedang',
  cafe_opening_hours JSONB DEFAULT NULL,
  cafe_photos TEXT[] DEFAULT '{}',
  cafe_facility_slugs TEXT[] DEFAULT '{}'
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_cafe_id UUID;
  v_clean_url TEXT;
  v_default_hours JSONB := '{
    "senin": "08:00-22:00",
    "selasa": "08:00-22:00",
    "rabu": "08:00-22:00",
    "kamis": "08:00-22:00",
    "jumat": "08:00-22:00",
    "sabtu": "08:00-22:00",
    "minggu": "08:00-22:00"
  }'::jsonb;
BEGIN
  IF char_length(trim(COALESCE(cafe_name, ''))) < 2 THEN
    RAISE EXCEPTION 'Nama kafe minimal 2 karakter.' USING ERRCODE = '22023';
  END IF;

  IF char_length(trim(COALESCE(cafe_address, ''))) < 5 THEN
    RAISE EXCEPTION 'Alamat kafe minimal 5 karakter.' USING ERRCODE = '22023';
  END IF;

  IF char_length(trim(COALESCE(cafe_city, ''))) < 2 THEN
    RAISE EXCEPTION 'Nama kota minimal 2 karakter.' USING ERRCODE = '22023';
  END IF;

  IF cafe_lat IS NULL OR cafe_lat < -90 OR cafe_lat > 90 THEN
    RAISE EXCEPTION 'Latitude tidak valid.' USING ERRCODE = '22023';
  END IF;

  IF cafe_lng IS NULL OR cafe_lng < -180 OR cafe_lng > 180 THEN
    RAISE EXCEPTION 'Longitude tidak valid.' USING ERRCODE = '22023';
  END IF;

  IF COALESCE(cafe_min_price, 0) < 0 THEN
    RAISE EXCEPTION 'Harga minimum tidak boleh negatif.' USING ERRCODE = '22023';
  END IF;

  IF cafe_photos IS NOT NULL AND cardinality(cafe_photos) > 3 THEN
    RAISE EXCEPTION 'Maksimal 3 foto yang diizinkan.' USING ERRCODE = '22023';
  END IF;

  v_clean_url := NULLIF(trim(COALESCE(cafe_google_maps_url, '')), '');
  IF v_clean_url IS NOT NULL
     AND v_clean_url !~* '^https://(maps\.app\.goo\.gl|goo\.gl/maps|(www\.)?google\.[a-z.]+/maps|maps\.google\.com)' THEN
    RAISE EXCEPTION 'Format URL Google Maps tidak valid.' USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.cafes (
    name,
    address,
    city,
    location,
    google_maps_url,
    min_price,
    outlet_status,
    wifi_speed,
    noise_level,
    opening_hours,
    photos,
    status
  )
  VALUES (
    trim(cafe_name),
    trim(cafe_address),
    trim(cafe_city),
    ST_SetSRID(ST_MakePoint(cafe_lng, cafe_lat), 4326)::geography,
    v_clean_url,
    COALESCE(cafe_min_price, 20000),
    cafe_outlet_status,
    cafe_wifi_speed,
    cafe_noise_level,
    COALESCE(cafe_opening_hours, v_default_hours),
    COALESCE(cafe_photos, '{}'::text[]),
    'pending'
  )
  RETURNING id INTO v_cafe_id;

  IF cafe_facility_slugs IS NOT NULL AND cardinality(cafe_facility_slugs) > 0 THEN
    INSERT INTO public.cafe_facilities (cafe_id, facility_id)
    SELECT v_cafe_id, f.id
    FROM public.facilities f
    WHERE f.slug = ANY(cafe_facility_slugs)
    ON CONFLICT DO NOTHING;
  END IF;

  RETURN v_cafe_id;
END;
$$;

REVOKE ALL ON FUNCTION public.submit_cafe_contribution(
  TEXT, TEXT, TEXT, DOUBLE PRECISION, DOUBLE PRECISION, TEXT, INT, TEXT, TEXT, TEXT, JSONB, TEXT[], TEXT[]
) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.submit_cafe_contribution(
  TEXT, TEXT, TEXT, DOUBLE PRECISION, DOUBLE PRECISION, TEXT, INT, TEXT, TEXT, TEXT, JSONB, TEXT[], TEXT[]
) TO anon, authenticated;
