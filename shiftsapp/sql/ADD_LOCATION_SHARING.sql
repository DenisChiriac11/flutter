-- ============================================
-- ADD LOCATION SHARING FUNCTIONALITY
-- ============================================
-- Adaugă câmpuri pentru share location în profiles
-- ============================================

-- Adaugă coloane pentru location sharing
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS share_location BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS latitude DOUBLE PRECISION,
ADD COLUMN IF NOT EXISTS longitude DOUBLE PRECISION,
ADD COLUMN IF NOT EXISTS location_updated_at TIMESTAMP WITH TIME ZONE;

-- Creează index pentru performanță
CREATE INDEX IF NOT EXISTS idx_profiles_share_location ON public.profiles(share_location) WHERE share_location = true;

-- ============================================
-- VERIFICARE
-- ============================================
-- SELECT column_name, data_type 
-- FROM information_schema.columns 
-- WHERE table_name = 'profiles' AND column_name IN ('share_location', 'latitude', 'longitude');



