-- Add Foreign Key Constraint for Device Deletion Handling
-- This migration adds a foreign key constraint to endurance_profiles.preferred_device_id
-- that references training_devices.id with ON DELETE SET NULL behavior

-- Migration: add_endurance_profiles_device_foreign_key.sql
-- Purpose: Ensure data integrity when devices are deleted
-- Behavior: When a device is deleted, all endurance profiles using that device
--           will have their preferred_device_id automatically set to NULL

-- Step 1: Add the foreign key constraint
ALTER TABLE endurance_profiles
ADD CONSTRAINT fk_endurance_profiles_preferred_device
FOREIGN KEY (preferred_device_id)
REFERENCES training_devices(id)
ON DELETE SET NULL
ON UPDATE CASCADE;

-- Step 2: Create index for performance (foreign key lookups)
CREATE INDEX IF NOT EXISTS idx_endurance_profiles_preferred_device_id 
ON endurance_profiles(preferred_device_id);

-- Step 3: Add comment for documentation
COMMENT ON CONSTRAINT fk_endurance_profiles_preferred_device ON endurance_profiles 
IS 'Foreign key constraint ensuring endurance profiles reference valid training devices. ON DELETE SET NULL preserves profile configurations when devices are deleted.';

-- Verification queries (run these to test the constraint):
/*
-- Test 1: Verify constraint was created
SELECT tc.constraint_name, tc.table_name, kcu.column_name, 
       ccu.table_name AS foreign_table_name,
       ccu.column_name AS foreign_column_name,
       rc.delete_rule, rc.update_rule
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
  AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
  AND ccu.table_schema = tc.table_schema
JOIN information_schema.referential_constraints AS rc
  ON tc.constraint_name = rc.constraint_name
  AND tc.table_schema = rc.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
  AND tc.table_name = 'endurance_profiles'
  AND kcu.column_name = 'preferred_device_id';

-- Test 2: Test the constraint behavior
-- Insert test data:
INSERT INTO training_devices (id, user_id, size_mm, nickname, color_hex, created_at, updated_at)
VALUES ('test-device-123', auth.uid(), 20.0, 'Test Device', '#FF0000', NOW(), NOW());

INSERT INTO endurance_profiles (id, user_id, name, preferred_device_id, created_at, updated_at)
VALUES ('test-profile-123', auth.uid(), 'Test Profile', 'test-device-123', NOW(), NOW());

-- Verify profile references device:
SELECT name, preferred_device_id FROM endurance_profiles WHERE id = 'test-profile-123';

-- Delete device (should trigger ON DELETE SET NULL):
DELETE FROM training_devices WHERE id = 'test-device-123';

-- Verify profile's preferred_device_id is now NULL:
SELECT name, preferred_device_id FROM endurance_profiles WHERE id = 'test-profile-123';

-- Cleanup test data:
DELETE FROM endurance_profiles WHERE id = 'test-profile-123';
*/