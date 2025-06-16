-- User Profiles Table Migration
-- This migration adds user profile functionality for onboarding
-- Run this in Supabase SQL Editor

-- Only create user_profiles table if it doesn't exist
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  date_of_birth date NOT NULL,
  gender text NOT NULL CHECK (gender IN ('male', 'female', 'other')),
  weight_kg decimal(5,2) NOT NULL, -- Always stored in kg
  height_cm decimal(5,2) NOT NULL, -- Always stored in cm
  onboard_complete boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT user_profiles_pkey PRIMARY KEY (id),
  CONSTRAINT user_profiles_user_id_unique UNIQUE (user_id)
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist and recreate them
DROP POLICY IF EXISTS "Users can view own profile" ON public.user_profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.user_profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.user_profiles;

-- RLS Policies - users can only access their own profile
CREATE POLICY "Users can view own profile" ON public.user_profiles
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own profile" ON public.user_profiles
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own profile" ON public.user_profiles
  FOR UPDATE USING (auth.uid() = user_id);

-- Check PowerSync publication type and add table if needed
DO $$
DECLARE
  pub_alltables boolean;
BEGIN
  -- Check if publication is FOR ALL TABLES
  SELECT puballtables INTO pub_alltables 
  FROM pg_publication 
  WHERE pubname = 'powersync';
  
  IF pub_alltables THEN
    RAISE NOTICE 'PowerSync publication is FOR ALL TABLES - user_profiles will be automatically included';
  ELSE
    -- Try to add the table to the publication
    BEGIN
      ALTER PUBLICATION powersync ADD TABLE user_profiles;
      RAISE NOTICE 'Added user_profiles table to powersync publication';
    EXCEPTION
      WHEN duplicate_object THEN
        RAISE NOTICE 'Table user_profiles already exists in publication powersync';
    END;
  END IF;
END $$;

-- Create updated_at trigger function if it doesn't exist
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Drop existing trigger if it exists and recreate it
DROP TRIGGER IF EXISTS update_user_profiles_updated_at ON public.user_profiles;

-- Add trigger to automatically update updated_at column
CREATE TRIGGER update_user_profiles_updated_at
    BEFORE UPDATE ON public.user_profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();