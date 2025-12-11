-- ============================================
-- COMPLETE FIX FOR INFINITE RECURSION ERROR
-- ============================================
-- Rulează acest script pentru a rezolva complet problema de recursiune
-- ============================================

-- PASUL 1: Șterge policy-ul problematic
DROP POLICY IF EXISTS "Users can view same station members" ON public.profiles;

-- PASUL 2: Șterge funcția veche dacă există
DROP FUNCTION IF EXISTS public.get_user_station_id(UUID);

-- PASUL 3: Creează funcție SQL care evită recursiunea
CREATE OR REPLACE FUNCTION public.get_user_station_id(user_uuid UUID)
RETURNS TEXT AS $$
DECLARE
  result TEXT;
BEGIN
  -- SECURITY DEFINER permite accesul fără să activeze RLS (evită recursiunea)
  SELECT station_id INTO result
  FROM public.profiles 
  WHERE id = user_uuid 
  LIMIT 1;
  
  RETURN result;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- PASUL 4: Grant execute permission
GRANT EXECUTE ON FUNCTION public.get_user_station_id(UUID) TO authenticated;

-- PASUL 5: Creează policy NOU fără recursiune
CREATE POLICY "Users can view same station members"
    ON public.profiles FOR SELECT
    USING (
        auth.uid() IS NOT NULL
        AND
        public.get_user_station_id(auth.uid()) IS NOT NULL
        AND
        station_id = public.get_user_station_id(auth.uid())
        AND
        id != auth.uid()
    );

-- ============================================
-- VERIFICARE
-- ============================================
-- SELECT * FROM pg_policies WHERE tablename = 'profiles';
-- Ar trebui să vezi policy-ul "Users can view same station members"

-- ============================================
-- TESTARE
-- ============================================
-- După ce rulezi acest script, testează:
-- 1. Salvează o secție pentru un utilizator
-- 2. Verifică că nu mai apare eroarea de recursiune
-- 3. Verifică că Team Overview funcționează corect



