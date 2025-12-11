-- ============================================
-- EXTEND SESSION DURATION BY 10 SECONDS
-- ============================================
-- Notă: Durata sesiunii în Supabase este configurată în Dashboard
-- Nu poate fi modificată direct prin SQL
-- ============================================

-- Pentru a prelungi sesiunea cu 10 secunde, trebuie să:
-- 1. Mergi la Supabase Dashboard → Authentication → Settings
-- 2. Găsește "JWT expiry" sau "Session duration"
-- 3. Modifică de la default (3600 secunde = 1 oră) la 3610 secunde (1 oră + 10 secunde)

-- ============================================
-- ALTERNATIVĂ: Refresh Token în Cod
-- ============================================
-- Poți prelungi sesiunea în cod prin refresh token
-- Vezi implementarea în main.dart sau auth service

-- ============================================
-- VERIFICARE SETĂRI SUPABASE
-- ============================================
-- 1. Mergi la: https://supabase.com/dashboard/project/eeawsdeiwyesypgabfgu/auth/settings
-- 2. Caută "JWT expiry" sau "Access token lifetime"
-- 3. Modifică la 3610 (1 oră + 10 secunde)
-- 4. Salvează modificările



