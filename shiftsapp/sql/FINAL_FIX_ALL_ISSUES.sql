-- ============================================
-- FINAL FIX - REZOLVĂ TOATE PROBLEMELE
-- ============================================
-- Rulează acest script pentru a rezolva:
-- 1. RLS policies care blochează salvarea
-- 2. Permisiuni pentru INSERT/UPDATE
-- 3. Verificare că totul funcționează
-- ============================================

-- ============================================
-- PASUL 1: ȘTERGE TOATE POLICIES EXISTENTE
-- ============================================
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Stations are viewable by everyone" ON public.stations;
DROP POLICY IF EXISTS "Stations are public" ON public.stations;
DROP POLICY IF EXISTS "Users can view own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can insert own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can update own shifts" ON public.shifts;
DROP POLICY IF EXISTS "Users can delete own shifts" ON public.shifts;

-- ============================================
-- PASUL 2: CREEAZĂ TABELE (dacă nu există)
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

CREATE TABLE IF NOT EXISTS public.stations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    county TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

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
-- PASUL 3: ACTIVEAZĂ RLS
-- ============================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shifts ENABLE ROW LEVEL SECURITY;

-- ============================================
-- PASUL 4: CREEAZĂ RLS POLICIES CORECTE
-- ============================================

-- PROFILES: Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- PROFILES: Users can update their own profile (IMPORTANT: WITH CHECK)
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- PROFILES: Users can insert their own profile (IMPORTANT: WITH CHECK)
CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- STATIONS: Everyone can view stations
CREATE POLICY "Stations are public"
    ON public.stations FOR SELECT
    USING (true);

-- SHIFTS: Users can view their own shifts
CREATE POLICY "Users can view own shifts"
    ON public.shifts FOR SELECT
    USING (auth.uid() = user_id);

-- SHIFTS: Users can insert their own shifts
CREATE POLICY "Users can insert own shifts"
    ON public.shifts FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- SHIFTS: Users can update their own shifts
CREATE POLICY "Users can update own shifts"
    ON public.shifts FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- SHIFTS: Users can delete their own shifts
CREATE POLICY "Users can delete own shifts"
    ON public.shifts FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================
-- PASUL 5: GRANT PERMISSIONS EXPLICIT
-- ============================================
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.stations TO authenticated;
GRANT ALL ON public.shifts TO authenticated;

-- ============================================
-- PASUL 6: CREEAZĂ INDEXURI (pentru performanță)
-- ============================================
CREATE INDEX IF NOT EXISTS idx_profiles_station_id ON public.profiles(station_id);
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);
CREATE INDEX IF NOT EXISTS idx_shifts_user_id ON public.shifts(user_id);
CREATE INDEX IF NOT EXISTS idx_shifts_date ON public.shifts(shift_date);
CREATE INDEX IF NOT EXISTS idx_stations_county ON public.stations(county);

-- ============================================
-- PASUL 7: CREEAZĂ FUNCȚIE PENTRU updated_at
-- ============================================
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = TIMEZONE('utc'::text, NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- PASUL 8: CREEAZĂ TRIGGERS PENTRU updated_at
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
-- VERIFICARE FINALĂ
-- ============================================
-- După ce rulezi acest script, verifică:
-- SELECT * FROM pg_policies WHERE tablename = 'profiles';
-- Ar trebui să vezi 3 policies pentru profiles

-- ============================================
-- SETUP COMPLET!
-- ============================================
-- Acum ar trebui să funcționeze:
-- ✅ Sign In - salvează în profiles
-- ✅ Selectare secție - salvează în profiles.station_id
-- ✅ Reset password - verifică email
-- ✅ Persistență după logout/login



