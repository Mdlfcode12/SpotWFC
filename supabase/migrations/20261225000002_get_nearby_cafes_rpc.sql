-- SpotWFC MVP — Nearby Cafes Spatial RPC (PostGIS)
-- Extends PRD Section 6.3 with city, google_maps_url, opening_hours, search_query, and filter_city.

CREATE OR REPLACE FUNCTION public.get_nearby_cafes(
  user_lat DOUBLE PRECISION,
  user_lng DOUBLE PRECISION,
  radius_meters INT DEFAULT 5000,
  filter_outlet TEXT DEFAULT NULL,
  filter_wifi TEXT DEFAULT NULL,
  filter_noise TEXT DEFAULT NULL,
  max_price INT DEFAULT NULL,
  required_facilities TEXT[] DEFAULT NULL,
  search_query TEXT DEFAULT NULL,
  filter_city TEXT DEFAULT NULL
)
RETURNS TABLE (
  id UUID,
  name TEXT,
  address TEXT,
  city TEXT,
  google_maps_url TEXT,
  min_price INT,
  outlet_status TEXT,
  wifi_speed TEXT,
  noise_level TEXT,
  opening_hours JSONB,
  photos TEXT[],
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  distance_meters DOUBLE PRECISION,
  facilities TEXT[]
)
LANGUAGE sql
STABLE
SET search_path = public, extensions
AS $$
  SELECT
    c.id,
    c.name,
    c.address,
    c.city,
    c.google_maps_url,
    c.min_price,
    c.outlet_status,
    c.wifi_speed,
    c.noise_level,
    c.opening_hours,
    c.photos,
    ST_Y(c.location::geometry) AS lat,
    ST_X(c.location::geometry) AS lng,
    ST_Distance(
      c.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
    ) AS distance_meters,
    COALESCE(
      (
        SELECT ARRAY_AGG(f.slug ORDER BY f.slug)
        FROM public.cafe_facilities cf
        JOIN public.facilities f ON f.id = cf.facility_id
        WHERE cf.cafe_id = c.id
      ),
      '{}'::text[]
    ) AS facilities
  FROM public.cafes c
  WHERE c.status = 'approved'
    AND ST_DWithin(
      c.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
      GREATEST(radius_meters, 100)
    )
    AND (filter_outlet IS NULL OR c.outlet_status = filter_outlet)
    AND (filter_wifi IS NULL OR c.wifi_speed = filter_wifi)
    AND (filter_noise IS NULL OR c.noise_level = filter_noise)
    AND (max_price IS NULL OR c.min_price <= max_price)
    AND (
      filter_city IS NULL
      OR trim(filter_city) = ''
      OR lower(c.city) = lower(trim(filter_city))
    )
    AND (
      search_query IS NULL
      OR trim(search_query) = ''
      OR c.name ILIKE '%' || trim(search_query) || '%'
      OR c.address ILIKE '%' || trim(search_query) || '%'
    )
    AND (
      required_facilities IS NULL
      OR cardinality(required_facilities) = 0
      OR COALESCE(
        (
          SELECT ARRAY_AGG(f.slug)
          FROM public.cafe_facilities cf
          JOIN public.facilities f ON f.id = cf.facility_id
          WHERE cf.cafe_id = c.id
        ),
        '{}'::text[]
      ) @> required_facilities
    )
  ORDER BY distance_meters ASC
  LIMIT 50;
$$;
