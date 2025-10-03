-- Add UNIQUE constraint on (user_id, name) to prevent duplicate training profile names per user
-- This ensures data integrity at the database level

-- First, check if there are any existing duplicates and rename them
-- (This is safe to run even if there are no duplicates)
WITH duplicates AS (
  SELECT user_id, name, MIN(created_at) as earliest_created
  FROM training_profiles
  GROUP BY user_id, name
  HAVING COUNT(*) > 1
),
ranked_profiles AS (
  SELECT
    tp.id,
    tp.user_id,
    tp.name,
    tp.created_at,
    ROW_NUMBER() OVER (PARTITION BY tp.user_id, tp.name ORDER BY tp.created_at) as rn
  FROM training_profiles tp
  INNER JOIN duplicates d
    ON tp.user_id = d.user_id
    AND tp.name = d.name
)
UPDATE training_profiles
SET name = training_profiles.name || ' (' || ranked_profiles.rn || ')'
FROM ranked_profiles
WHERE training_profiles.id = ranked_profiles.id
  AND ranked_profiles.rn > 1;

-- Add the unique constraint
ALTER TABLE training_profiles
ADD CONSTRAINT unique_user_training_profile_name
UNIQUE (user_id, name);

-- Add comment for documentation
COMMENT ON CONSTRAINT unique_user_training_profile_name ON training_profiles IS 'Ensures each user has unique training profile names';
