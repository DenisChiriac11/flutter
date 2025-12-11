-- ============================================
-- FIX TEAM OVERVIEW - PERMITE VEDEREA UTILIZATORILOR DIN ACEEAȘI SECȚIE
-- ============================================
-- Rulează acest script pentru a permite utilizatorilor să vadă
-- alți utilizatori din aceeași secție în Team Overview
-- ============================================

-- Șterge policy-ul vechi care permite doar SELECT pentru propriul profil
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;

-- Creează policy care permite SELECT pentru propriul profil
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- Creează policy NOU care permite SELECT pentru utilizatorii din aceeași secție
-- Un utilizator poate vedea alți utilizatori doar dacă:
-- 1. Amândoi au selectat o secție (station_id nu este NULL)
-- 2. Amândoi au aceeași station_id
CREATE POLICY "Users can view same station members"
    ON public.profiles FOR SELECT
    USING (
        -- Utilizatorul curent are o secție selectată
        EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.station_id IS NOT NULL
        )
        AND
        -- Și profilul vizat are aceeași secție ca utilizatorul curent
        station_id = (
            SELECT p.station_id FROM public.profiles p
            WHERE p.id = auth.uid() AND p.station_id IS NOT NULL
        )
        AND
        -- Nu permite să-ți vezi propriul profil prin această policy (folosește policy-ul de mai sus)
        id != auth.uid()
    );

-- ============================================
-- VERIFICARE
-- ============================================
-- După ce rulezi acest script, verifică:
-- SELECT * FROM pg_policies WHERE tablename = 'profiles';
-- Ar trebui să vezi 4 policies pentru profiles:
-- 1. "Users can view own profile"
-- 2. "Users can view same station members" (NOU)
-- 3. "Users can update own profile"
-- 4. "Users can insert own profile"



