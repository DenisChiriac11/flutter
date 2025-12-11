-- ============================================
-- FIX: Disable trigger that causes "Database error saving new user"
-- ============================================
-- Run this in Supabase SQL Editor to fix the signup error
-- This disables the automatic profile creation trigger
-- The app will create profiles manually instead

-- Drop the problematic trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- The app code will handle profile creation manually
-- This is safer and gives you more control

-- Verify trigger is removed
SELECT tgname FROM pg_trigger WHERE tgname = 'on_auth_user_created';
-- Should return no rows



