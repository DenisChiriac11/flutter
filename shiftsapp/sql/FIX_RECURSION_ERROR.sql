-- ============================================
-- FIX INFINITE RECURSION ERROR IN RLS POLICY
-- ============================================
-- Problema: Policy-ul "Users can view same station members" creează recursiune
-- când face UPDATE/INSERT pentru că verifică din nou tabelul profiles
-- ============================================

-- 1. Șterge policy-ul problematic care creează recursiune
DROP POLICY IF EXISTS "Users can view same station members" ON public.profiles;

-- 2. Șterge funcția veche dacă există
DROP FUNCTION IF EXISTS public.get_user_station_id(UUID);

-- 3. Creează o funcție SQL care verifică station_id fără recursiune
-- SECURITY DEFINER permite funcției să acceseze tabelul fără să activeze RLS
-- STABLE spune că funcția returnează același rezultat pentru aceeași intrare
CREATE OR REPLACE FUNCTION public.get_user_station_id(user_uuid UUID)
RETURNS TEXT AS $$
DECLARE
  result TEXT;
BEGIN
  -- Folosește SECURITY DEFINER pentru a evita recursiunea RLS
  SELECT station_id INTO result
  FROM public.profiles 
  WHERE id = user_uuid 
  LIMIT 1;
  
  RETURN result;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- 4. Grant execute permission pentru authenticated users
GRANT EXECUTE ON FUNCTION public.get_user_station_id(UUID) TO authenticated;

-- 5. Creează policy NOU care folosește funcția (evită recursiunea)
CREATE POLICY "Users can view same station members"
    ON public.profiles FOR SELECT
    USING (
        -- Utilizatorul curent este autentificat
        auth.uid() IS NOT NULL
        AND
        -- Utilizatorul curent are o secție selectată (folosește funcția pentru a evita recursiunea)
        public.get_user_station_id(auth.uid()) IS NOT NULL
        AND
        -- Și profilul vizat are aceeași secție ca utilizatorul curent
        station_id = public.get_user_station_id(auth.uid())
        AND
        -- Nu permite să-ți vezi propriul profil prin această policy
        id != auth.uid()
    );

-- ============================================
-- VERIFICARE
-- ============================================
-- După ce rulezi acest script, verifică:
-- SELECT * FROM pg_policies WHERE tablename = 'profiles';
-- Ar trebui să vezi policy-ul "Users can view same station members" fără recursiune

-- ============================================
-- NOTĂ IMPORTANTĂ
-- ============================================
-- Funcția folosește SECURITY DEFINER pentru a evita recursiunea
-- și STABLE pentru performanță (nu se modifică în timpul unei query-uri)

