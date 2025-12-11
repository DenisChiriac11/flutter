-- ============================================
-- STEP 1: CLEANUP - ȘTERGE TOT DIN SUPABASE
-- ============================================
-- ATENȚIE: Acest script șterge TOATE datele!
-- Rulează-l DOAR dacă vrei să începi de la zero
-- ============================================

-- 1. Șterge toate trigger-urile
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP TRIGGER IF EXISTS set_updated_at_profiles ON public.profiles;
DROP TRIGGER IF EXISTS set_updated_at_shifts ON public.shifts;

-- 2. Șterge toate funcțiile
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;
DROP FUNCTION IF EXISTS public.handle_updated_at() CASCADE;

-- 3. Șterge toate policies (RLS)
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Stations are viewable by everyone" ON public.stations;
DROP POLICY IF EXISTS "Users can view own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can insert own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can update own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can delete own shifts" ON public.shifts;

-- 4. Dezactivează RLS
ALTER TABLE IF EXISTS public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.stations DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.shifts DISABLE ROW LEVEL SECURITY;

-- 5. Șterge toate tabelele (ȘTERGE TOATE DATELE!)
DROP TABLE IF EXISTS public.shifts CASCADE;
DROP TABLE IF EXISTS public.stations CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;

-- 6. Șterge indexurile (dacă există)
DROP INDEX IF EXISTS idx_profiles_station_id;
DROP INDEX IF EXISTS idx_shifts_user_id;
DROP INDEX IF EXISTS idx_shifts_date;
DROP INDEX IF EXISTS idx_stations_county;

-- ============================================
-- CLEANUP COMPLET!
-- ============================================
-- Acum poți rula scriptul 02_complete_setup.sql
-- pentru a crea totul de la zero



