-- ============================================
-- SCRIPT COMPLET SETUP SUPABASE - SHIFTS SCHEDULER
-- ============================================
-- Rulează acest script în Supabase SQL Editor
-- Creează tot ce este necesar pentru aplicație
-- ============================================

-- ============================================
-- 1. CREATE PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT,
    first_name TEXT,
    last_name TEXT,
    station_id TEXT,
    role TEXT DEFAULT 'Operator',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- ============================================
-- 2. CREATE STATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.stations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    county TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- ============================================
-- 3. CREATE SHIFTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.shifts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    shift_date DATE NOT NULL,
    shift_code TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    UNIQUE(user_id, shift_date)
);

-- ============================================
-- 4. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shifts ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 5. DROP EXISTING POLICIES (if any)
-- ============================================
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Stations are viewable by everyone" ON public.stations;
DROP POLICY IF EXISTS "Users can view own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can insert own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can update own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can delete own shifts" ON public.shifts;

-- ============================================
-- 6. CREATE RLS POLICIES FOR PROFILES
-- ============================================

-- Users can read their own profile
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- Users can update their own profile (including station_id)
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================
-- 7. CREATE RLS POLICIES FOR STATIONS
-- ============================================

-- Everyone can read stations (public data)
CREATE POLICY "Stations are viewable by everyone"
    ON public.stations FOR SELECT
    USING (true);

-- ============================================
-- 8. CREATE RLS POLICIES FOR SHIFTS
-- ============================================

-- Users can view their own shifts
CREATE POLICY "Users can view own shifts"
    ON public.shifts FOR SELECT
    USING (auth.uid() = user_id);

-- Users can insert their own shifts
CREATE POLICY "Users can insert own shifts"
    ON public.shifts FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own shifts
CREATE POLICY "Users can update own shifts"
    ON public.shifts FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own shifts
CREATE POLICY "Users can delete own shifts"
    ON public.shifts FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================
-- 9. CREATE INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX IF NOT EXISTS idx_profiles_station_id ON public.profiles(station_id);
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);
CREATE INDEX IF NOT EXISTS idx_shifts_user_id ON public.shifts(user_id);
CREATE INDEX IF NOT EXISTS idx_shifts_date ON public.shifts(shift_date);
CREATE INDEX IF NOT EXISTS idx_stations_county ON public.stations(county);

-- ============================================
-- 10. CREATE FUNCTION TO UPDATE updated_at TIMESTAMP
-- ============================================
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = TIMEZONE('utc'::text, NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 11. CREATE TRIGGERS FOR updated_at
-- ============================================
DROP TRIGGER IF EXISTS set_updated_at_profiles ON public.profiles;
CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_shifts ON public.shifts;
CREATE TRIGGER set_updated_at_shifts
    BEFORE UPDATE ON public.shifts
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================
-- 12. ENSURE NO AUTO-PROFILE TRIGGER EXISTS
-- ============================================
-- IMPORTANT: We do NOT create a trigger for auto-creating profiles
-- The app code will create profiles manually after signup
-- This prevents "Database error saving new user" errors
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;

-- ============================================
-- 13. GRANT PERMISSIONS
-- ============================================
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT ON public.stations TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.shifts TO authenticated;

-- ============================================
-- SETUP COMPLETE! ✅
-- ============================================
-- 
-- Structura creată:
-- ✅ Tabelul 'profiles' cu toate coloanele necesare
-- ✅ Tabelul 'stations' pentru stațiile de poliție
-- ✅ Tabelul 'shifts' pentru programările de schimburi
-- ✅ RLS policies pentru securitate
-- ✅ Indexuri pentru performanță
-- ✅ Trigger-uri pentru updated_at
-- ✅ NU există trigger pentru auto-profil (aplicația o face manual)
-- 
-- Aplicația poate acum:
-- ✅ Crea utilizatori în auth.users (automat)
-- ✅ Salva profile în profiles (manual din cod)
-- ✅ Salva secții în profiles.station_id
-- ✅ Resetare parolă cu verificare email
-- ✅ Totul funcționează fără erori!



