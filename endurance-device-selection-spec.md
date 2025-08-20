# Endurance Profile Device Selection Feature Specification

## Problem Statement

Currently, endurance profiles support percentage-based power modes (% max pull, % average max pull, % today's max pull) but lack device context. When users have multiple training devices with different max pull capabilities, the system cannot determine which device's historical data to use for target calculations. Additionally, the system needs to determine which hand data to use (left/right/both) for the selected device.

## Feature Overview

Implement device selection for endurance profiles to ensure accurate power target calculations based on device-specific max pull history combined with hand preference settings.

## Core Solution: Hybrid Device Selection Approach

### Device Selection at Profile Creation
- Add device preference to endurance profile configuration
- Show device selector during profile creation (similar to max pull save flow)
- Display ALL user devices with clear data availability indicators
- Auto-select user's most frequently used device (highest session count, ties broken by most recent session)
- Users must select a specific device (no "Any Device" option for better UX)

### Data Validation Strategy
- Show all user devices in selector regardless of data availability
- Clearly indicate data availability status for each device (session count or "No sessions yet")
- Allow selection of devices without data but show warning modal explaining consequences
- Block percentage-based power modes entirely if user has no max pull sessions at all
- Manual mode always remains available as fallback

## User Flow Scenarios

### Scenario A: User with Multi-Device Data
**User Profile**: Multiple devices with session history
- Device selector shows all devices with session counts
- Most used device auto-selected
- User must choose a specific device
- Profile saves successfully with device preference

### Scenario B: Single Device with Data
**User Profile**: One device with session history
- Device auto-selected (no choice needed)
- Streamlined experience with single device

### Scenario C: No Max Pull Data
**User Profile**: Devices exist but no max pull sessions
- Percentage modes blocked with clear message
- User guided to complete max pull session first
- Manual mode remains available as fallback

### Scenario D: Device with No Sessions
**User Profile**: User selects device without session data
- Warning modal explains that percentage targets will be unavailable
- Profile saves with device preference for future use
- At session launch, percentage modes will be blocked until device has session data

## Device Deletion Handling

### Cascade Deletion Approach
When user deletes a training device:

**Impact Analysis**
- System identifies all endurance profiles using deleted device
- Shows confirmation modal listing affected profiles
- Clearly states historical sessions will be preserved

**Deletion Process**
- Delete endurance profiles referencing the device
- Delete the device from training devices table
- Preserve max pull sessions for historical accuracy
- No orphaned profile references remain

**Confirmation Flow**
User sees comprehensive impact before confirming:
- Number of endurance profiles to be deleted
- List of specific profile names
- Number of historical sessions preserved
- Clear action buttons: Cancel vs Delete Device & Profiles

## Historical Data Management

### Device Metadata Preservation
Enhance existing max pull sessions table (which already stores device_id) with complete device snapshot:
- Device name at time of session
- Device size in millimeters
- Device color information
- Original device ID reference (already exists)

### Session Classification
**Current Device Sessions**
- Device ID exists in current training devices
- Use current device information for display
- Include in endurance target calculations
- Standard display formatting

**Deleted Device Sessions**
- Device ID no longer exists in training devices
- Use snapshot metadata for display
- Mark clearly as deleted device
- Exclude from endurance target calculations

### Data Filtering Logic
**For Endurance Target Calculations**
- Source of truth: training_devices table (current user devices)
- Filter sessions to existing devices only
- Combine with targetHands setting (left/right/both) for hand-specific calculations
- Ignore sessions from deleted devices completely
- Ensure targets based on equipment user currently owns

**For Historical Analysis**
- Source: Complete session history regardless of device status
- Include all sessions from current and deleted devices
- Use snapshot metadata for proper device labeling
- Maintain complete training record with proper status indicators

## Edge Cases and Handling

### Device Name Conflicts
**Scenario**: User deletes device, then creates new device with identical name/color
- System distinguishes by device ID
- Historical sessions remain linked to original device ID
- New sessions link to new device ID
- Historical display shows both sets appropriately

### Data Availability Edge Cases
**No Sessions on Selected Device at Session Launch**
- Block percentage-based power modes entirely
- Show clear error message: "No max pull data available for selected device"
- User must complete max pull session on selected device or change to manual mode
- No automatic fallback to other modes

**Sessions Missing Device ID (Existing Data)**
- Clean up existing data structure during active development
- Update sessions without device_id to have proper device references
- Exclude incomplete data from device-specific calculations

**Device Deletion After Profile Creation**
- Profile becomes invalid at session launch
- User prompted to select alternative device before proceeding
- Options: update profile permanently or select device just for this session
- No automatic device substitution

### Hand Selection Integration
**Target Hands + Device Combination**
- Profile stores both preferredDeviceId AND targetHands setting
- Target calculation filters to selected device, then applies hand preference
- Left hand only: use maxPullLeft from selected device sessions
- Right hand only: use maxPullRight from selected device sessions  
- Both hands: use weaker hand as limiting factor from selected device sessions

**Hand-Specific Data Validation**
- Device considered "has data" only if required hand data exists
- Left hand profile: device must have sessions with valid maxPullLeft values
- Right hand profile: device must have sessions with valid maxPullRight values
- Both hands profile: device must have sessions with both hand values

**Device-Specific Hand Combination Logic**
- All calculations are device-specific (no aggregation across devices)
- Left hand only: use maxPullLeft from selected device sessions
- Right hand only: use maxPullRight from selected device sessions
- Both hands: use weaker hand as limiting factor from selected device sessions

### Active Development Data Updates
**Clean Implementation Strategy**
- Update max_pull_sessions table to include device snapshot fields
- Populate snapshot data for existing sessions using current device information
- Update existing endurance profiles to require device selection
- All profiles must have valid device preference (no null preferred_device_id)
- No backward compatibility or migration logic required

## Database Schema Updates

### Endurance Profiles Table
**New Field Required**
- `preferred_device_id`: UUID reference to training_devices table
- Required field (not nullable) - all profiles must have specific device preference
- No foreign key constraint (allow orphaned references for deletion handling)

### Max Pull Sessions Table
**New Fields Required**
- `device_name`: TEXT - Device nickname at time of session
- `device_size_mm`: REAL - Device size at time of session  
- `device_color_hex`: TEXT - Device color at time of session

**Data Update Strategy**
- Populate new fields for existing sessions using current device data
- Update existing endurance profiles to have valid device selection
- Clean data structure with no compatibility requirements

## Target Calculation Service Updates

### Device-Specific Statistics
**New Filtering Capabilities**
- Calculate statistics for specific device only
- Exclude sessions from deleted devices
- Support hand-specific filtering per device
- No aggregation across devices (device-specific calculations only)

### Error Handling for Insufficient Data
**When Selected Device Has No Data**
1. Block percentage-based power modes completely
2. Display clear error message about missing data requirement
3. Force user to either complete max pull session or switch to manual mode
4. No automatic fallbacks or mode switching

## Profile Management Workflows

### Profile Creation Flow
- User selects power mode (percentage-based triggers device selection)
- Device selector appears with all devices and data indicators
- User must select a specific device (with warning if no data)
- Profile saves with required device preference
- Hand selection (targetHands) works with selected device preference

### Profile Editing Flow
- Display current device selection clearly in device selector
- Allow user to change device selection with same validation as creation
- Re-validate data availability when device preference changes
- Hand selection validation re-runs when device changes
- Update profile with new device preference

### Session Launch Validation Flow
**Sequence of Validation Checks**
1. Profile has valid device preference (not orphaned)
2. Selected device exists in current training devices
3. Selected device has sufficient data for chosen targetHands
4. If validation fails: show device selection modal before proceeding
5. User options: update profile permanently or select device for this session only

**One-Time Device Override Logic**
- User can select different device just for current session
- Original profile device preference remains unchanged
- Target calculation uses override device for this session only
- Next session launch uses original profile device preference

## User Experience Considerations

### Device Selection Interface
**Visual Design Requirements**
- Clear indication of session count per device
- Visual status indicators (data available, no data, deleted)
- Device color and size display for identification
- Warning states for devices without data

### Deletion Confirmation
**Information Requirements**
- Impact summary before deletion
- List of affected endurance profiles
- Historical data preservation assurance
- Clear action consequences

### Historical Display
**Status Indicators Required**
- Current device sessions (normal display)
- Deleted device sessions (marked as deleted with snapshot data)
- Device metadata preservation using snapshot fields
- Clear visual distinction between current and deleted device data

## Implementation Priority

### Phase 1: Database Schema and Core Selection
- Add preferred_device_id field to endurance_profiles table
- Add device snapshot fields to max_pull_sessions table
- Implement device selector in profile creation
- Basic data validation and error handling

### Phase 2: Target Calculation Integration
- Update endurance target calculation service with device filtering
- Implement hand selection integration with device-specific data
- Add proper error handling for insufficient data scenarios

### Phase 3: Deletion and Historical Management
- Cascade deletion confirmation flow with impact analysis
- Device metadata preservation in new sessions
- Enhanced historical display with status indicators
- Complete data source separation (current vs historical)

## Success Criteria

**Functional Requirements**
- Users can select specific devices for endurance targets
- Accurate power calculations based on device-specific data
- Clean device deletion without orphaned references
- Complete historical data preservation

**User Experience Requirements**
- Clear feedback about data availability
- Intuitive device selection process
- Comprehensive deletion impact communication
- Seamless historical data display

**Data Integrity Requirements**
- No orphaned endurance profile references after device deletion
- Complete device context preservation using snapshot data in sessions
- Clean separation between current devices (training_devices table) and historical data
- Reliable target calculations using device + hand combination
- No automatic fallbacks or mode switching when data insufficient