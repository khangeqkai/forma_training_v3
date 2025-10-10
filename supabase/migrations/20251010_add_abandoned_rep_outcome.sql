-- Migration: Add 'abandoned' to rep_outcome check constraint
-- This allows tracking reps that were in progress when user navigated away

-- Drop the existing check constraint
ALTER TABLE training_breakdown
DROP CONSTRAINT IF EXISTS training_breakdown_rep_outcome_check;

-- Add new constraint with 'abandoned' included
ALTER TABLE training_breakdown
ADD CONSTRAINT training_breakdown_rep_outcome_check
CHECK (rep_outcome IN ('success', 'failed_low_force', 'abandoned'));

-- Note: The allowed rep_outcome values are now:
-- - 'success': Rep completed successfully
-- - 'failed_low_force': Rep failed due to dropping below target during grace period
-- - 'abandoned': Rep was in progress when user pressed back button (partial data saved)
