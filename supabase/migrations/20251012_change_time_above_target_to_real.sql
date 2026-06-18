-- Migration: Change time columns from INTEGER to REAL for 1 decimal precision
-- Purpose: Store precise timing (e.g., 5.3s, 6.7s) instead of rounded integers
-- Date: 2025-10-12

-- PostgreSQL/Supabase supports ALTER COLUMN TYPE directly

-- training_breakdown table
ALTER TABLE training_breakdown
ALTER COLUMN time_above_target_seconds TYPE REAL
USING time_above_target_seconds::REAL;

ALTER TABLE training_breakdown
ALTER COLUMN actual_duration_seconds TYPE REAL
USING actual_duration_seconds::REAL;

-- training_session table (session-level actual_duration_seconds)
ALTER TABLE training_session
ALTER COLUMN actual_duration_seconds TYPE REAL
USING actual_duration_seconds::REAL;
