-- ============================================
-- FIX RLS POLICIES - REZOLVĂ PROBLEMA DE SALVARE
-- ============================================
-- Rulează acest script pentru a corecta RLS policies
-- ============================================

-- 1. Șterge policies existente pentru profiles
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;

-- 2. Creează policies corecte pentru profiles
-- Users can read their own profile
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- Users can update their own profile (including station_id)
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Users can insert their own profile (IMPORTANT: permite INSERT când utilizatorul este autentificat)
CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- 3. Verifică că RLS este activat
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 4. Grant permissions explicit
GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT USAGE ON SCHEMA public TO authenticated;

-- ============================================
-- VERIFICARE
-- ============================================
-- După ce rulezi acest script, verifică că policies există:
-- SELECT * FROM pg_policies WHERE tablename = 'profiles';



