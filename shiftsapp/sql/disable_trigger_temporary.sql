-- ============================================
-- TEMPORARY FIX: DISABLE AUTO-PROFILE CREATION
-- ============================================
-- Run this if the trigger is causing errors
-- This disables the automatic profile creation
-- Profiles will be created manually by the app instead

-- Drop the trigger (profiles will be created by app code)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Keep the function in case you want to re-enable it later
-- (Don't drop the function, just the trigger)

-- Now profiles will be created by the app when users sign up
-- This is safer and gives you more control



