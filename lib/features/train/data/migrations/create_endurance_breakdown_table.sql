-- Migration: Create endurance_breakdown table for granular rep analysis
-- This table stores individual compressed rep data extracted from endurance sessions
-- PostgreSQL version

CREATE TABLE endurance_breakdown (
  -- Primary identification
  id TEXT PRIMARY KEY NOT NULL,                    -- Simple UUID (no business logic embedded)
  user_id TEXT NOT NULL,                          -- Required for PowerSync user-level sync
  endurance_session_id TEXT NOT NULL,             -- FK to endurance_sessions table (UUID as text)
  rep_sequence_number INTEGER NOT NULL,           -- Rep number in entire session (1, 2, 3...)
  
  -- Rep classification
  hand TEXT NOT NULL CHECK (hand IN ('left', 'right', 'none')), -- Hand selection for this rep
  set_number INTEGER NOT NULL DEFAULT 1,          -- Set number (1, 2, 3...)
  rep_in_set_number INTEGER NOT NULL,            -- Rep number within the set (1, 2, 3...)
  
  -- Temporal data boundaries (indices in original session data)
  start_sample_index INTEGER NOT NULL,           -- Start index in original temporal data
  end_sample_index INTEGER NOT NULL,             -- End index in original temporal data
  sample_count INTEGER NOT NULL,                 -- Number of samples in this rep
  
  -- Rep outcome and timing
  ending_type TEXT NOT NULL CHECK (ending_type IN (
    'success',           -- Normal completion
    'failed',            -- Rep failed (force dropped)
    'skip',              -- User skipped during rep
    'rest_skip',         -- Rest period skipped
    'set_rest_skip',     -- Set rest period skipped
    'session_end_mid_rep' -- Session ended during rep
  )),
  rep_duration_ms INTEGER NOT NULL,              -- Total rep duration
  work_time_ms INTEGER,                          -- Active work time in target zone
  
  -- Force metrics for this rep
  max_force REAL NOT NULL,                       -- Peak force during rep (kg)
  avg_force REAL NOT NULL,                       -- Average force during rep (kg)
  force_std_dev REAL,                            -- Force standard deviation
  time_in_zone REAL,                             -- Time spent in target zone (0-1)
  
  -- Event tracking
  event_count INTEGER NOT NULL DEFAULT 0,        -- Number of training events during rep
  
  -- Compressed temporal data (Base64 encoded compressed force + events for this rep)
  compressed_temporal_data TEXT NOT NULL,        -- Individual rep's compressed temporal blob
  compression_ratio REAL NOT NULL,               -- Achieved compression ratio
  
  -- Timestamps
  start_timestamp TEXT NOT NULL,                 -- ISO timestamp when rep started
  end_timestamp TEXT,                            -- ISO timestamp when rep ended (NULL if incomplete)
  
  -- Metadata
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
  
  -- Optional analysis data (JSON)
  analysis_metadata TEXT                         -- Additional computed metrics as JSON
  
  -- Foreign key constraint (commented out due to type mismatch - endurance_sessions.id is uuid, we use text)
  -- FOREIGN KEY (endurance_session_id) REFERENCES endurance_sessions(id) ON DELETE CASCADE
  -- Note: Foreign key constraint disabled due to uuid/text type mismatch
  -- Application-level referential integrity should be maintained
);

-- Indexes for efficient querying
CREATE INDEX idx_endurance_breakdown_user_id ON endurance_breakdown(user_id);
CREATE INDEX idx_endurance_breakdown_session_id ON endurance_breakdown(endurance_session_id);
CREATE INDEX idx_endurance_breakdown_sequence ON endurance_breakdown(endurance_session_id, rep_sequence_number);
CREATE INDEX idx_endurance_breakdown_set_rep ON endurance_breakdown(endurance_session_id, set_number, rep_in_set_number);
CREATE INDEX idx_endurance_breakdown_hand ON endurance_breakdown(hand);
CREATE INDEX idx_endurance_breakdown_outcome ON endurance_breakdown(ending_type);
CREATE INDEX idx_endurance_breakdown_timestamp ON endurance_breakdown(start_timestamp);

-- Constraints
CREATE UNIQUE INDEX idx_endurance_breakdown_unique_rep ON endurance_breakdown(endurance_session_id, rep_sequence_number);

-- Function to update updated_at timestamp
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