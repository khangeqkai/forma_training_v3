# Endurance Session Data Structure

## Overview
This document defines the lean data structure for endurance training sessions, focusing on storing only essential fields that cannot be computed from other data. All derived metrics (totals, averages, counts) are calculated on-demand to minimize database storage.

## Session-Level Fields (Essential)

### 1. Session Duration
- **Type**: Duration (seconds)
- **Description**: Total elapsed time from session start to session end
- **Why Essential**: Cannot be computed without storing start/end timestamps
- **Includes**: Work time + rest time + any pauses or interruptions
- **Example**: 930 seconds (15 minutes 30 seconds)

### 2. Total Work Time  
- **Type**: Duration (seconds)
- **Description**: Sum of all time spent attempting reps (excludes rest periods)
- **Why Essential**: Expensive to compute by summing all rep times from JSON
- **Edge Cases**: 
  - Failed reps still contribute to work time
  - Time hanging before pulling counts as work time
- **Example**: 480 seconds (8 minutes actual pulling time)

### 3. Per-Rep JSON Data
- **Type**: JSON object
- **Description**: Detailed rep-by-rep performance data separated by hand
- **Why Essential**: Raw source data for all computed metrics
- **Structure**: See "Per-Rep Data Structure" section below
- **Edge Cases**: 
  - Failed reps may have incomplete data
  - Single-hand modes will have empty data for unused hand

### 4. Endurance Profile Snapshot
- **Type**: JSON object
- **Description**: Complete copy of endurance profile configuration used
- **Why Essential**: Original profile may be modified or deleted after session
- **Includes**: Sets config, work/rest durations, target hands, power mode, grace period
- **Edge Cases**: Profile defaults used if user's profile was incomplete

### 5. Device Snapshot
- **Type**: JSON object  
- **Description**: Device details at time of session
- **Why Essential**: Device may be sold, deleted, or reconfigured later
- **Includes**: Device name, size (mm), color, calibration data, firmware version
- **Edge Cases**: Device disconnection during session may result in partial data

### 6. User Profile Snapshot
- **Type**: JSON object
- **Description**: User's physical profile at time of session
- **Why Essential**: User data changes over time, need historical context
- **Includes**: Current weight, bouldering grade/scale, sport climbing grade/scale
- **Edge Cases**: Missing user data filled with reasonable defaults

### 7. Max Pull Snapshot  
- **Type**: JSON object
- **Description**: User's max pull values (left/right hands) used for target calculations
- **Why Essential**: Max pull improves over time, need to know baseline for this session's targets
- **Includes**: Left/right hand max pull (kg), date of test, device ID, device-specific flag
- **Edge Cases**: 
  - No max pull data available - session cannot proceed
  - Max pull from different device - tracked with device_id and device_specific fields

### 8. Calculated Target Values
- **Type**: JSON object  
- **Description**: Actual target force values (kg) used during session
- **Why Essential**: Cannot recreate exact targets if max pull or profile percentages change
- **Includes**: Target force per set (accounting for varying percentages), tolerance ranges
- **Edge Cases**: Manual mode targets stored as-entered by user

### 9. Temporal Data Blob
- **Type**: Uint8List (compressed binary)
- **Description**: High-frequency force data captured at 60Hz throughout entire session
- **Why Essential**: Detailed force curves cannot be recreated from per-rep summaries
- **Compression**: Uses DualStreamCompressionService for 50-55% size reduction
- **Contains**: (timestamp, HandSelection, force_value) tuples for entire session
- **Edge Cases**: 
  - May be null if data collection failed
  - Compressed size varies based on session length and force variability
  - Decompression required for detailed force curve analysis

## Per-Rep Data Structure

### Left Hand Data
```json
{
  "left_hand": {
    "set_1": {
      "rep_1": {
        "status": "completed",
        "time_seconds": 20.0,
        "target_force_kg": 40.0,
        "average_force_kg": 38.5,
        "peak_force_kg": 42.1,
        "time_in_target_zone_seconds": 18.2,
        "zone_exits_count": 2,
        "target_power_percentage": 50,
        "force_std_dev_in_zone": 1.2
      },
      "rep_2": {
        "status": "failed",
        "time_seconds": 12.0,
        "target_force_kg": 40.0,
        "average_force_kg": 35.2,
        "peak_force_kg": 39.8,
        "time_in_target_zone_seconds": 8.1,
        "zone_exits_count": 4,
        "target_power_percentage": 50,
        "force_std_dev_in_zone": null
      }
    }
  }
}
```

### Right Hand Data  
```json
{
  "right_hand": {
    "set_1": {
      "rep_1": { /* same structure as left hand */ }
    }
  }
}
```

## Per-Rep Field Definitions

### status
- **Values**: "completed" or "failed"
- **Determination**: 
  - "completed" = user held target force for full configured duration
  - "failed" = grace period expired (stayed out of zone too long)

### time_seconds  
- **Description**: Total time from rep start to rep end
- **Includes**: Hanging time + pulling time + any hesitation
- **Edge Cases**: Failed reps have shorter times than configured duration

### target_force_kg
- **Description**: The prescribed force user should maintain
- **Source**: Calculated from profile percentage + user's max pull
- **Edge Cases**: Manual mode uses user-entered values

### average_force_kg
- **Description**: Mean force across entire rep attempt duration
- **Calculation**: Sum of all force readings / number of readings
- **Edge Cases**: Includes hanging periods (low force) in average

### peak_force_kg  
- **Description**: Highest force value reached during rep
- **Use Case**: Shows if user can hit target but can't sustain it
- **Edge Cases**: May exceed target significantly during overpull attempts

### time_in_target_zone_seconds
- **Description**: Duration spent within acceptable force range
- **Redundant for**: Successful reps (always equals configured time)
- **Useful for**: Failed reps to measure partial success
- **Edge Cases**: May be 0 if user never reached target zone

### zone_exits_count
- **Description**: Number of times user dropped out of target zone  
- **Calculation**: Count transitions from in-zone to out-of-zone
- **Use Cases**: 
  - Successful reps: Measures stability/consistency
  - Failed reps: Shows struggle intensity before failure

### target_power_percentage
- **Description**: What % of max pull this target represented
- **Example**: 40kg target with 80kg max pull = 50%
- **Use Case**: Context for comparing sessions across different strength levels

### force_std_dev_in_zone  
- **Description**: Standard deviation of force readings when in target zone
- **Calculation**: Only includes readings within acceptable range
- **Null Cases**: If user never entered target zone
- **Use Case**: Measures control quality during correct performance

## Computed Fields (Not Stored)

The following metrics are calculated on-demand from the stored data:

- **Total Rest Time**: Session duration - total work time
- **Completed Reps (Left/Right)**: Count "completed" status from JSON
- **Failed Reps (Left/Right)**: Count "failed" status from JSON  
- **Success Rate**: Completed / (completed + failed)
- **Average Force (Session)**: Weighted average from all reps
- **Peak Force (Session)**: Maximum of all rep peaks
- **Total Zone Exits**: Sum from all reps
- **Work-to-Rest Ratio**: Total work time / total rest time
- **Hand Balance Metrics**: Compare left vs right performance
- **Fatigue Analysis**: Performance decline across sets
- **Target Accuracy**: Overall achievement vs prescribed targets

## Design Rationale

### Lean Storage Philosophy
- Store only data that cannot be computed from other fields
- Reduce database size and complexity
- Accept higher query processing cost for analytics
- Ensure historical data completeness through snapshots

### Edge Case Handling
- Failed reps still provide valuable partial data
- Missing user/device data handled with reasonable defaults
- Profile/device deletion doesn't break historical analysis
- Single-hand modes leave unused hand data empty

### Future Extensibility  
- JSON structures allow adding new per-rep metrics without schema changes
- Snapshot approach preserves context even as system evolves
- Computed metrics can be added without touching stored data