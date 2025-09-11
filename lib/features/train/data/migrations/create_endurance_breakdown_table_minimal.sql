-- Migration: Create minimal endurance_breakdown table for granular rep analysis
-- This table stores individual compressed rep data extracted from endurance sessions
-- Minimal design: only store essential data, derive everything else from main session + compressed data
-- PostgreSQL version

CREATE TABLE endurance_breakdown (
  -- Primary identification
  id TEXT PRIMARY KEY NOT NULL,                    -- Simple UUID (no business logic embedded)
  user_id TEXT NOT NULL,                          -- Required for PowerSync user-level sync
  endurance_session_id TEXT NOT NULL,             -- FK to endurance_sessions table (UUID as text)
  
  -- Rep classification (minimal metadata for efficient queries)
  hand TEXT NOT NULL CHECK (hand IN ('left', 'right', 'none')), -- Hand selection for this rep
  set_number INTEGER NOT NULL DEFAULT 1,          -- Set number (1, 2, 3...)
  rep_in_set_number INTEGER NOT NULL,            -- Rep number within the set (1, 2, 3...)
  
  -- Core data storage
  compressed_temporal_data TEXT NOT NULL,        -- Base64-encoded compressed force+event data (contains all temporal info)
  
  -- Audit fields
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), -- Record creation timestamp
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()  -- Last modification timestamp
  
  -- Note: All other data (force stats, duration, events, etc.) can be derived from:
  -- 1. Parent endurance_sessions table (session-level metadata)
  -- 2. Decompressing compressed_temporal_data (rep-specific force/event data)
  -- This keeps the table minimal and eliminates data duplication
);

-- Indexes for efficient querying (minimal set)
CREATE INDEX idx_endurance_breakdown_user_id ON endurance_breakdown(user_id);
CREATE INDEX idx_endurance_breakdown_session_id ON endurance_breakdown(endurance_session_id);
CREATE INDEX idx_endurance_breakdown_set_rep ON endurance_breakdown(endurance_session_id, set_number, rep_in_set_number);
CREATE INDEX idx_endurance_breakdown_hand ON endurance_breakdown(hand);

-- Trigger function for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update updated_at on changes
CREATE TRIGGER endurance_breakdown_updated_at
  BEFORE UPDATE ON endurance_breakdown
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- RLS (Row Level Security) policies
ALTER TABLE endurance_breakdown ENABLE ROW LEVEL SECURITY;

-- Users can only access their own rep breakdowns
CREATE POLICY "Users can view own endurance rep breakdowns" ON endurance_breakdown
    FOR SELECT USING (auth.uid()::text = user_id);

CREATE POLICY "Users can insert own endurance rep breakdowns" ON endurance_breakdown
    FOR INSERT WITH CHECK (auth.uid()::text = user_id);

CREATE POLICY "Users can update own endurance rep breakdowns" ON endurance_breakdown
    FOR UPDATE USING (auth.uid()::text = user_id);

CREATE POLICY "Users can delete own endurance rep breakdowns" ON endurance_breakdown
    FOR DELETE USING (auth.uid()::text = user_id);

-- Comments for documentation
COMMENT ON TABLE endurance_breakdown IS 'Individual compressed rep data from endurance sessions - minimal storage design';
COMMENT ON COLUMN endurance_breakdown.compressed_temporal_data IS 'Contains all rep temporal data: force samples, events, durations, stats';
COMMENT ON COLUMN endurance_breakdown.hand IS 'Primary hand for this rep - used for efficient querying';
COMMENT ON COLUMN endurance_breakdown.set_number IS 'Set number within the session';
COMMENT ON COLUMN endurance_breakdown.rep_in_set_number IS 'Rep number within the set';