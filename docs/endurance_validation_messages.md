# Endurance Training Validation Error Messages

## Overview
This document lists all validation error messages for endurance training profiles based on power mode and target hands combinations.

## Error Message Matrix

### 1. Manual Mode (Default)
- ✅ **Never shows max pull errors** - Uses climbing grade-based targets
- Only shows device selection errors if no device is configured

### 2. % Max Pull & % Average Max Pull Modes

#### No Historical Data
| Target Hands | Error Message |
|--------------|---------------|
| All | "No max pull sessions found for [device]. Please complete at least one max pull session with this device." |

#### Has Some Data, Missing Required Hand
| Target Hands | Current Data | Error Message |
|--------------|--------------|---------------|
| Left | Only right-hand data | "[Device] has right-hand data only. Please complete a left-hand max pull session (minimum 3kg required)." |
| Left | No valid left data | "[Device] has no valid left-hand data (minimum 3kg required). Please complete a left-hand max pull session." |
| Right | Only left-hand data | "[Device] has left-hand data only. Please complete a right-hand max pull session (minimum 3kg required)." |
| Right | No valid right data | "[Device] has no valid right-hand data (minimum 3kg required). Please complete a right-hand max pull session." |
| Both | Only left-hand data | "[Device] has only left-hand data. Please complete a right-hand max pull session to enable both-hands training (minimum 3kg per hand required)." |
| Both | Only right-hand data | "[Device] has only right-hand data. Please complete a left-hand max pull session to enable both-hands training (minimum 3kg per hand required)." |
| Both | Separate hand data, no combined session | "[Device] has separate hand data but no session with both hands valid. Please complete a max pull session with both hands (minimum 3kg per hand required)." |
| Both | No valid data | "[Device] lacks valid data for both hands (minimum 3kg per hand required). Please complete max pull sessions for both hands." |

### 3. % Today's Max Pull Mode

#### No Historical Data
| Target Hands | Error Message |
|--------------|---------------|
| All | "No max pull sessions found for [device]. Please complete at least one max pull session with this device." |

#### Has Historical Data, But None Today
| Target Hands | Error Message |
|--------------|---------------|
| All | "Complete a max pull session with [device] today before using '% Today's Max Pull' mode." |

#### Has Data Today, But Wrong Configuration

##### Left Hand Target
| Today's Data | Error Message |
|--------------|---------------|
| Only right-hand | "You have right-hand data for [device] today, but need left-hand data. Complete a left-hand max pull session (minimum 3kg required)." |
| Both hands, left < 3kg | "Your left-hand measurement for [device] today is below 3kg. Complete a valid left-hand max pull session." |
| No valid left data | "Complete a valid left-hand max pull session with [device] today (minimum 3kg required)." |

##### Right Hand Target
| Today's Data | Error Message |
|--------------|---------------|
| Only left-hand | "You have left-hand data for [device] today, but need right-hand data. Complete a right-hand max pull session (minimum 3kg required)." |
| Both hands, right < 3kg | "Your right-hand measurement for [device] today is below 3kg. Complete a valid right-hand max pull session." |
| No valid right data | "Complete a valid right-hand max pull session with [device] today (minimum 3kg required)." |

##### Both Hands Target
| Today's Data | Error Message |
|--------------|---------------|
| Only left-hand | "You have only left-hand data for [device] today. Complete a right-hand max pull session to enable both-hands training (minimum 3kg per hand)." |
| Only right-hand | "You have only right-hand data for [device] today. Complete a left-hand max pull session to enable both-hands training (minimum 3kg per hand)." |
| Separate sessions | "You have separate hand measurements for [device] today, but need both hands valid in a single session. Complete a max pull session with both hands (minimum 3kg per hand)." |
| One hand < 3kg | "Your [weak-hand]-hand measurement for [device] today is below 3kg. Complete a valid both-hands max pull session." |
| No valid data | "Complete a valid both-hands max pull session with [device] today (minimum 3kg per hand)." |

## Actionable Dialog

When validation fails for percentage modes, users see an actionable dialog with:

1. **Warning Icon** - Visual indicator of the issue
2. **Title** - "Max Pull Required"
3. **Specific Error Message** - One of the messages above
4. **Call to Action** - Contextual based on error:
   - "Would you like to measure your left-hand max with [device] now?"
   - "Would you like to measure your right-hand max with [device] now?"
   - "Would you like to measure your both-hands max with [device] now?"
   - "Would you like to measure today's max with [device] now?"
5. **Action Buttons**:
   - **Yes** → Navigate to max pull with pre-configured settings
   - **No** → Stay on profile page

## Auto-Recovery Flow

After completing a guided max pull session:
1. Automatically returns to endurance profile
2. Waits 500ms for state updates
3. Retries launching endurance training
4. Training starts successfully with new data

## Implementation Files

- `device_hand_validation_service.dart` - Core validation logic and error messages
- `endurance_training_validation_service.dart` - Power mode specific validation
- `validate_device_hand_data_usecase.dart` - Use case orchestration
- `actionable_validation_dialog.dart` - User-facing dialog UI

## Key Design Principles

1. **No Silent Fallbacks** - Always explicit errors, never default values
2. **Actionable Guidance** - Every error tells user exactly what to do
3. **Hand-Specific** - Messages specify which hand(s) need measurement
4. **Device-Specific** - Always mentions the specific device name
5. **3kg Minimum** - Consistent threshold across all validations