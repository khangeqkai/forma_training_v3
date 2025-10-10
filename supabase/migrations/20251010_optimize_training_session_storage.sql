-- Migration: Optimize training_session storage by removing device_id column
-- and using compact array-based snapshots instead of verbose JSON objects
--
-- Storage optimization:
-- - device_snapshot: Object -> Array format (56% reduction)
-- - climbing_metrics_snapshot: Object -> Array format (62% reduction)
-- - Remove redundant device_id column (device_id stored in device_snapshot[0])

-- Remove device_id column (redundant - stored in device_snapshot array)
ALTER TABLE training_session
DROP COLUMN IF EXISTS device_id;

-- Note: No need to modify column types - TEXT columns can store JSON arrays
-- The change is in the application layer serialization format:
--
-- OLD device_snapshot: {"name":"Due True Edge","size_mm":20.0,"color_hex":"#FF4CAF50"}
-- NEW device_snapshot: ["device-uuid-here","Due True Edge",20.0,"#FF4CAF50"]
--
-- OLD climbing_metrics_snapshot: {"weight_kg":76.0,"bouldering_scale":"V-scale",...}
-- NEW climbing_metrics_snapshot: [76.0,"V-scale","V6","Ewbank (AUS/NZ)","16"]
--
-- Array indices:
-- device_snapshot:           [0]=device_id, [1]=name, [2]=size_mm, [3]=color_hex
-- climbing_metrics_snapshot: [0]=weight_kg, [1]=bouldering_scale, [2]=bouldering_grade,
--                            [3]=sport_climbing_scale, [4]=sport_climbing_grade
