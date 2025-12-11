-- ============================================
-- STEP 2: COMPLETE SETUP - CREEAZĂ TOT DE LA ZERO
-- ============================================
-- Rulează acest script DUPĂ ce ai rulat 01_cleanup_everything.sql
-- ============================================

-- ============================================
-- 1. CREATE PROFILES TABLE
-- ============================================
CREATE TABLE public.profiles (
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
-- 2. CREATE STATIONS TABLE (optional)
-- ============================================
CREATE TABLE public.stations (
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
CREATE TABLE public.shifts (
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
-- 5. CREATE RLS POLICIES FOR PROFILES
-- ============================================

-- Users can read their own profile
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================
-- 6. CREATE RLS POLICIES FOR STATIONS
-- ============================================

-- Everyone can read stations (they're public data)
CREATE POLICY "Stations are viewable by everyone"
    ON public.stations FOR SELECT
    USING (true);

-- ============================================
-- 7. CREATE RLS POLICIES FOR SHIFTS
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
-- 8. CREATE INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX idx_profiles_station_id ON public.profiles(station_id);
CREATE INDEX idx_shifts_user_id ON public.shifts(user_id);
CREATE INDEX idx_shifts_date ON public.shifts(shift_date);
CREATE INDEX idx_stations_county ON public.stations(county);

-- ============================================
-- 9. CREATE FUNCTION TO UPDATE updated_at TIMESTAMP
-- ============================================
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = TIMEZONE('utc'::text, NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 10. CREATE TRIGGERS FOR updated_at
-- ============================================
CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_shifts
    BEFORE UPDATE ON public.shifts
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================
-- 11. GRANT PERMISSIONS
-- ============================================
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.stations TO authenticated;
GRANT ALL ON public.shifts TO authenticated;

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- ✅ Tabelele sunt create
-- ✅ RLS policies sunt active
-- ✅ Trigger-urile funcționează
-- ✅ Indexurile sunt create
-- ✅ NU există trigger pentru auto-creare profil (aplicația o face manual)
-- 
-- Acum aplicația ta poate:
-- - Crea utilizatori în auth.users (automat)
-- - Crea profile în profiles (manual din cod)
-- - Salva secții în station_id
-- - Funcționează fără erori!



