-- Endurance Profiles Table
-- This table stores user-created endurance training profiles with all session settings
-- Supports PowerSync offline-first synchronization

CREATE TABLE endurance_profiles (
    -- Primary key and identification
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Profile configuration
    name TEXT NOT NULL,
    max_power_percentage INTEGER NOT NULL DEFAULT 40 CHECK (max_power_percentage >= 0 AND max_power_percentage <= 100),
    work_duration_seconds INTEGER NOT NULL DEFAULT 40 CHECK (work_duration_seconds > 0),
    rest_duration_seconds INTEGER NOT NULL DEFAULT 20 CHECK (rest_duration_seconds > 0),
    reps INTEGER NOT NULL DEFAULT 12 CHECK (reps > 0),
    sets INTEGER NOT NULL DEFAULT 2 CHECK (sets > 0),
    rest_between_sets_seconds INTEGER NOT NULL DEFAULT 300 CHECK (rest_between_sets_seconds >= 0),
    
    -- Training parameters
    target_hands TEXT NOT NULL DEFAULT 'both' CHECK (target_hands IN ('left', 'right', 'both')),
    power_mode TEXT NOT NULL DEFAULT 'percentMaxPull' CHECK (power_mode IN ('percentMaxPull', 'percentAverageMaxPull', 'percentTodaysMaxPull', 'manual')),
    manual_power_kg INTEGER NOT NULL DEFAULT 20 CHECK (manual_power_kg > 0),
    
    -- Profile metadata
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes for efficient queries
CREATE INDEX idx_endurance_profiles_user_id ON endurance_profiles(user_id);
CREATE INDEX idx_endurance_profiles_created_at ON endurance_profiles(created_at DESC);
CREATE INDEX idx_endurance_profiles_is_default ON endurance_profiles(is_default) WHERE is_default = TRUE;

-- RLS (Row Level Security) policies
ALTER TABLE endurance_profiles ENABLE ROW LEVEL SECURITY;

-- Users can only access their own profiles
CREATE POLICY "Users can view own endurance profiles" ON endurance_profiles
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own endurance profiles" ON endurance_profiles
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own endurance profiles" ON endurance_profiles
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own endurance profiles" ON endurance_profiles
    FOR DELETE USING (auth.uid() = user_id);

-- Trigger to automatically update the updated_at column
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_endurance_profiles_updated_at
    BEFORE UPDATE ON endurance_profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Insert default endurance profile for new users (optional)
-- This can be called manually or triggered when a user first accesses endurance training
CREATE OR REPLACE FUNCTION create_default_endurance_profile(user_uuid UUID)
RETURNS UUID AS $$
DECLARE
    profile_id UUID;
BEGIN
    INSERT INTO endurance_profiles (
        user_id,
        name,
        max_power_percentage,
        work_duration_seconds,
        rest_duration_seconds,
        reps,
        sets,
        rest_between_sets_seconds,
        target_hands,
        power_mode,
        manual_power_kg,
        is_default
    ) VALUES (
        user_uuid,
        'Endurance (Aerobic Capacity) — Intervals',
        40,
        40,
        20,
        12,
        2,
        300,
        'both',
        'percentMaxPull',
        20,
        TRUE
    ) RETURNING id INTO profile_id;
    
    RETURN profile_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Comments for documentation
COMMENT ON TABLE endurance_profiles IS 'User-created endurance training profiles with session settings';
COMMENT ON COLUMN endurance_profiles.max_power_percentage IS 'Target power as percentage (0-100)';
COMMENT ON COLUMN endurance_profiles.work_duration_seconds IS 'Duration of work intervals in seconds';
COMMENT ON COLUMN endurance_profiles.rest_duration_seconds IS 'Duration of rest intervals in seconds';
COMMENT ON COLUMN endurance_profiles.rest_between_sets_seconds IS 'Rest duration between sets in seconds';
COMMENT ON COLUMN endurance_profiles.target_hands IS 'Which hands to target: left, right, or both';
COMMENT ON COLUMN endurance_profiles.power_mode IS 'How power target is calculated';
COMMENT ON COLUMN endurance_profiles.manual_power_kg IS 'Manual power target in kg when power_mode is manual';
COMMENT ON COLUMN endurance_profiles.is_default IS 'Whether this is a default system profile';