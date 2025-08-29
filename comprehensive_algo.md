# Event-Based Dual-Stream Compression Algorithm

## Table of Contents
1. [Algorithm Overview](#algorithm-overview)
2. [Event Registry System](#event-registry-system)
3. [Compression Pipeline](#compression-pipeline)
4. [Decompression Logic](#decompression-logic)
5. [State Machine Design](#state-machine-design)
6. [Edge Case Coverage](#edge-case-coverage)
7. [Performance Characteristics](#performance-characteristics)
8. [Data Quality Assurance](#data-quality-assurance)
9. [Integration Points](#integration-points)
10. [Future Extensibility](#future-extensibility)

## Algorithm Overview

### Core Principle
The Event-Based Dual-Stream Compression Algorithm separates temporal training data into two optimized streams:
- **Stream 1**: Force deltas using zigzag + varint encoding for optimal numeric compression
- **Stream 2**: Training events using registry IDs and payload encoding for rich contextual information

### Key Innovation
Unlike the previous hand-only tracking system, this algorithm captures the complete training session context including set boundaries, repetition outcomes, rest periods, and app lifecycle events while maintaining superior compression ratios.

### Data Flow Architecture
```
Raw Training Data → Event Detection → Dual-Stream Separation → Compression → Base64 Storage
     ↓                    ↓                    ↓                  ↓              ↓
Force + Context → State Machine → Force Deltas + Events → GZIP → Database Blob
```

## Event Registry System

### Registry ID Allocation Strategy
- **IDs 1-99**: Core training events (sets, reps, rest periods)
- **IDs 100-199**: System/app lifecycle events
- **IDs 200-299**: Device-specific events (reserved for future)
- **IDs 300-399**: Advanced analytics events (reserved for future)

### Event Categories and Payload Requirements

#### Core Training Events (1-99)
| ID | Event Type | Payload | Description | Use Case |
|----|------------|---------|-------------|----------|
| 1 | SET_START | No | User began a new set | Set boundary detection |
| 2 | REP_START | No | Began a repetition | Rep timing analysis |
| 3 | REP_COMPLETE | No | Successfully completed a rep | Success rate tracking |
| 5 | SET_COMPLETE | No | Finished the current set | Set-based analytics |
| 6 | REST_START | No | User paused between reps (manual) | Manual vs automatic rest |
| 7 | REST_END | No | User resumed after manual rest | Rest period boundaries |
| 8 | HAND_SWITCH | Yes | Switched hands; payload: 0=left, 1=right | Hand performance comparison |
| 9 | REP_FAILED | No | Failed to complete a rep | Fatigue detection |

#### System Events (100-199)
| ID | Event Type | Payload | Description | Use Case |
|----|------------|---------|-------------|----------|
| 100 | SESSION_PAUSE | No | App went to background, BLE paused | Data quality tracking |
| 101 | SESSION_RESUME | No | App returned to foreground | Session continuity |
| 102 | REST_DURATION | Yes | Duration of rest in seconds | Precise rest timing |

### Payload Encoding Strategy
- **No Payload Events**: Single varint with event ID
- **With Payload Events**: Event ID varint + payload varint
- **Payload Validation**: Enforced at compression time to prevent invalid data

### Event Validation Rules
1. **Payload Consistency**: Events marked as requiring payload must have payload; others must not
2. **State Transitions**: Events must follow logical sequences (REP_START before REP_COMPLETE)
3. **Temporal Ordering**: Events must occur in chronological order within the stream
4. **Duplicate Prevention**: Identical consecutive events are filtered (except REST_DURATION)

## Compression Pipeline

### Phase 1: Data Collection and Event Detection
**Input Processing**:
- Force readings collected at 60Hz (16.67ms intervals)
- Simultaneous event detection through state machine analysis
- Multiple events can occur at single sample point
- Invalid or duplicate events filtered before compression

**Force Preprocessing**:
- Precision maintained at 1 decimal place (40.1kg → 401 internal representation)
- Delta calculation: current_force - previous_force
- Zigzag encoding applied to handle negative deltas efficiently

**Event Preprocessing**:
- Event validation against registry requirements
- Payload range checking (hand selection 0-2, rest duration 1-7200 seconds)
- Temporal ordering verification
- Sample index association for each event

### Phase 2: Stream Separation
**Force Delta Stream Preparation**:
- Baseline: First absolute force value (×10 for integer representation)
- Delta sequence: Subsequent force differences
- Zigzag encoding: Maps signed integers to unsigned for better varint compression
- Varint encoding: Variable-length integer encoding optimized for small values

**Event Stream Preparation**:
- Event ID encoding: Registry ID as varint
- Payload encoding: Optional payload as varint (if required by event type)
- Sample index tracking: Associates each event with its force sample position
- Compression optimization: Consecutive identical events merged where possible

### Phase 3: Binary Stream Construction
**Header Structure**:
```
[sample_count: 4 bytes little-endian]
[event_data_length: 4 bytes little-endian] 
```

**Event Data Section**:
```
For each event:
  [sample_index: varint] [event_id: varint] [payload: varint (optional)]
```

**Force Data Section**:
```
[baseline_force: zigzag+varint]
For each subsequent sample:
  [force_delta: zigzag+varint]
```

**Final Compression**:
- GZIP compression applied to entire binary stream
- Base64 encoding for database storage compatibility

## Decompression Logic

### Phase 1: Binary Stream Reconstruction
**Header Parsing**:
- Extract sample count and event data length from fixed-width header
- Validate header consistency (sample count > 0, event data length reasonable)
- Allocate appropriate buffer sizes for subsequent parsing

**Stream Splitting**:
- Event data section: First N bytes after header (N = event_data_length)
- Force data section: Remaining bytes after event data
- Boundary validation to prevent buffer overruns

### Phase 2: Event Stream Reconstruction
**Event Parsing Loop**:
- Parse sample index (varint)
- Parse event ID (varint)
- Lookup event type in registry by ID
- Parse payload if required by event type
- Validate event data consistency
- Build chronological event sequence

**Event Validation During Decompression**:
- Sample index within valid range (0 to sample_count-1)
- Event ID exists in registry
- Payload present/absent according to event requirements
- Chronological ordering maintained

### Phase 3: Force Stream Reconstruction
**Delta Decompression**:
- Parse baseline force (zigzag decode + ÷10 for decimal representation)
- Initialize running force value with baseline
- For each subsequent sample:
  - Parse delta (zigzag decode + ÷10)
  - Add delta to running force value
  - Apply precision formatting (toStringAsFixed(1) then parse)
  - Add to reconstructed force sequence

**Precision Maintenance**:
- Critical requirement: Maintain exact 1 decimal place precision throughout
- Apply precision formatting after each delta addition to prevent floating point drift
- Ensure reconstructed values exactly match original input values

### Phase 4: Timeline Reconstruction
**Temporal Alignment**:
- Generate timestamps starting from session start time
- 60Hz sampling rate: 16.67ms intervals between force samples
- REST_DURATION events: Skip timeline forward by rest duration
- SESSION_PAUSE/RESUME events: Mark data quality boundaries

**Event Association**:
- Associate events with their corresponding force samples by index
- Handle multiple events at single sample point
- Maintain chronological ordering within single sample

**Output Generation**:
- Combined timeline: force samples with associated events and timestamps
- Data quality markers: Identify gaps, pauses, and potential issues
- Rich context preservation: All training events maintained for analytics

## State Machine Design

### Training Session States
**Primary States**:
- **IDLE**: No active training, waiting for session start
- **SET_ACTIVE**: Currently executing a set of repetitions  
- **REP_ACTIVE**: Currently executing a specific repetition
- **REST_MANUAL**: User-initiated rest period between reps/sets
- **REST_AUTO**: System-detected rest period (low force threshold)
- **SESSION_PAUSED**: App backgrounded or BLE disconnected

**State Transition Matrix**:
```
From IDLE:
  → SET_ACTIVE (on SET_START event)
  → SESSION_PAUSED (on SESSION_PAUSE event)

From SET_ACTIVE:
  → REP_ACTIVE (on REP_START event)
  → REST_MANUAL (on REST_START event)
  → IDLE (on SET_COMPLETE event)
  → SESSION_PAUSED (on SESSION_PAUSE event)

From REP_ACTIVE:
  → SET_ACTIVE (on REP_COMPLETE event)
  → SET_ACTIVE (on REP_FAILED event)
  → REST_AUTO (on force < threshold for duration)
  → SESSION_PAUSED (on SESSION_PAUSE event)

From REST_MANUAL:
  → SET_ACTIVE (on REST_END event)
  → REP_ACTIVE (on REP_START event)
  → SESSION_PAUSED (on SESSION_PAUSE event)

From REST_AUTO:
  → REP_ACTIVE (on REP_START event)
  → SET_ACTIVE (on significant force increase)
  → SESSION_PAUSED (on SESSION_PAUSE event)

From SESSION_PAUSED:
  → [Previous State] (on SESSION_RESUME event)
```

### Event Generation Rules
**Automatic Event Detection**:
- **REP_START**: Force crosses threshold (>5.0kg) with valid hand selection
- **REST_AUTO**: Force remains below threshold (<5.0kg) for >1 second
- **REP_FAILED**: Force drops significantly during active rep phase
- **SESSION_PAUSE**: App lifecycle state change to background

**Manual Event Triggers**:
- **SET_START/COMPLETE**: User interface actions
- **REST_START/END**: User-initiated pause/resume buttons
- **HAND_SWITCH**: Explicit hand selection change in UI
- **REP_COMPLETE**: User confirms successful rep completion

### State Validation Logic
**Transition Validation**:
- Prevent impossible transitions (REP_COMPLETE without REP_START)
- Enforce temporal ordering (events must advance session timeline)
- Validate force data consistency with state changes

**Conflict Resolution**:
- Multiple simultaneous events: Process in priority order
- Contradictory state indicators: Force data takes precedence over manual events
- Missing state transitions: Auto-generate required intermediate events

## Edge Case Coverage

### Data Collection Edge Cases

#### **Case 1: Rapid Force Oscillations**
**Scenario**: Force readings oscillate rapidly around threshold values
**Problem**: Generates excessive REP_START/REST_AUTO event noise
**Solution**: Implement hysteresis thresholds (different thresholds for entering/exiting states)
**Implementation**: REP_START at 5.0kg, REST_AUTO at 3.0kg with minimum duration requirements

#### **Case 2: Simultaneous Multiple Events**
**Scenario**: User completes rep and immediately switches hands at same sample
**Events Generated**: REP_COMPLETE + HAND_SWITCH at sample index N
**Encoding**: Both events encoded with same sample index, processed in chronological order
**Decompression**: Both events associated with single timeline point

#### **Case 3: Extended Zero Force Periods**
**Scenario**: User completely releases device for extended periods
**Problem**: Large sequences of zero/near-zero force readings
**Solution**: REST_DURATION events compress long zero sequences into single duration marker
**Benefit**: Transforms 1800 samples (30 seconds) into single 3-byte event

### App Lifecycle Edge Cases

#### **Case 4: Abrupt App Termination**
**Scenario**: System kills app or app crashes during active training
**Detection**: Session ends with no SESSION_PAUSE or clean termination events
**Handling**: Mark session as incomplete, preserve all data up to termination point
**Recovery**: On app restart, offer session resumption if data exists

#### **Case 5: Extended Background Time**
**Scenario**: User leaves app backgrounded for hours
**Problem**: iOS/Android may terminate background processes
**Solution**: SESSION_PAUSE event with no corresponding RESUME indicates termination
**Data Preservation**: All data up to pause point retained, session marked incomplete

#### **Case 6: Background Time Limit Exceeded**
**Scenario**: App exceeds iOS/Android background execution limits
**Detection**: Background time > platform limits without user interaction
**Handling**: Automatic session suspension with REST_DURATION event
**Recovery**: Calculate actual pause duration on resume, insert appropriate events

### Data Quality Edge Cases

#### **Case 7: BLE Connection Interruption**
**Scenario**: Bluetooth connection drops mid-session
**Detection**: No force readings received for >2 seconds during active training
**Event Generation**: Automatic SESSION_PAUSE + eventual SESSION_RESUME on reconnection
**Data Handling**: Gap marked explicitly, no interpolation or assumption of zero force

#### **Case 8: Invalid Force Readings**
**Scenario**: BLE device sends corrupted or out-of-range force values
**Validation**: Force values outside physical limits (negative or >200kg) rejected
**Handling**: Continue with last valid reading, generate data quality warning
**Event Marking**: Could generate DEVICE_ERROR event for analytics

#### **Case 9: Clock Synchronization Issues**
**Scenario**: System clock changes during session (timezone, daylight saving)
**Impact**: Timestamp inconsistencies in session timeline
**Mitigation**: Use relative timestamps from session start, not absolute system time
**Recovery**: Timeline remains internally consistent regardless of system clock changes

### Compression Edge Cases

#### **Case 10: Event-Heavy Sessions**
**Scenario**: Extremely frequent hand switching or manual rest periods
**Problem**: Event stream becomes larger than force stream
**Optimization**: Event deduplication for identical consecutive events
**Fallback**: Algorithm gracefully handles event stream > force stream scenarios

#### **Case 11: Single-Sample Events**
**Scenario**: Events occurring at consecutive samples
**Encoding Challenge**: Sample index deltas could be 0 or 1 repeatedly  
**Optimization**: Delta compression for sample indices similar to force deltas
**Benefit**: Consecutive events compress efficiently even when frequent

#### **Case 12: Empty Training Sessions**
**Scenario**: User starts session but never applies significant force
**Data**: No REP_START events generated, only session lifecycle events
**Compression**: Minimal data (session boundaries + zero/low force readings)
**Analytics Value**: Still valuable for user engagement and session attempt tracking

### Decompression Edge Cases

#### **Case 13: Corrupted Event Data**
**Scenario**: Event stream contains invalid registry IDs or malformed payload
**Detection**: Registry lookup fails or payload validation fails
**Recovery**: Skip invalid events, continue decompression with warning markers
**Data Integrity**: Force stream remains intact even if event stream partially corrupted

#### **Case 14: Inconsistent Sample Counts**
**Scenario**: Header claims N samples but force stream contains M samples
**Detection**: Premature end of force data or excess data after expected end
**Handling**: Use actual data length, flag header inconsistency
**Analytics Impact**: Mark session as potentially corrupted but still usable

#### **Case 15: Event-Force Temporal Misalignment**
**Scenario**: Events reference sample indices beyond actual force data length
**Detection**: Event sample index > force sample count
**Recovery**: Clamp event index to valid range, flag timing inconsistency
**Data Preservation**: Maintain event information with corrected timing

## Performance Characteristics

### Compression Efficiency
**Force Stream Efficiency**:
- Delta compression: 60-80% reduction for typical force patterns
- Zigzag encoding: Optimizes negative deltas (common during force release)
- Varint encoding: Small deltas (±5kg) compress to 1-2 bytes instead of 4 bytes

**Event Stream Efficiency**:
- Registry IDs: Most common events (1-9) compress to single bytes
- Payload optimization: Hand selection (0-2) and rest duration (<7200s) compress efficiently
- Sample index deltas: Consecutive events compress well with delta encoding

**Overall Compression Ratios**:
- Typical training sessions: 50-65% reduction vs raw data
- Event-heavy sessions: 40-55% reduction (more events but richer data)
- Long rest periods: 70-85% reduction (REST_DURATION events very efficient)

### Processing Performance
**Compression Speed**:
- Target: Process 60Hz data in real-time with <1ms latency per sample
- Bottlenecks: Event validation and state machine processing
- Optimization: Batch processing for final compression phase

**Memory Usage**:
- In-memory buffers: Force deltas + event queue
- Peak usage during compression: ~2x final compressed size
- Streaming capability: Process sessions of arbitrary length

**Decompression Speed**:
- Target: Decompress full session in <100ms for typical 10-minute sessions
- Bottlenecks: Zigzag decoding and precision formatting
- Optimization: Lookup tables for common delta values

### Scalability Characteristics
**Session Length Scalability**:
- Algorithm complexity: O(n) where n = number of samples
- Memory usage: Linear with session length
- No practical upper limit on session duration

**Event Density Scalability**:
- Worst case: Event at every sample (still compresses efficiently)
- Best case: Few events over long session (exceptional compression)
- Graceful degradation: Performance remains acceptable at extreme event densities

## Data Quality Assurance

### Validation Levels
**Level 1: Input Validation**
- Force values within physical limits (0-200kg)
- Event types exist in registry
- Required payloads present, forbidden payloads absent
- Temporal ordering of events maintained

**Level 2: State Machine Validation**
- Event sequences follow valid state transitions
- Force data consistency with detected events
- Session lifecycle completeness (proper start/end)
- Data collection continuity (no unexplained gaps)

**Level 3: Compression Integrity**
- Round-trip testing: compress then decompress must yield identical data
- Header consistency: Sample counts match actual data lengths
- Stream boundary validation: Event/force streams properly separated
- Binary format compliance: All varint and header fields parseable

### Error Recovery Strategies
**Soft Errors (Recoverable)**:
- Invalid individual events: Skip event, continue processing
- Minor force data inconsistencies: Flag but preserve data
- Non-critical state transition violations: Auto-correct state
- Timing inconsistencies: Adjust timestamps, maintain sequence

**Hard Errors (Session-Threatening)**:
- Corrupted binary headers: Attempt header reconstruction
- Major data stream corruption: Preserve readable portions
- Complete BLE failure: Clean session termination with preservation
- System resource exhaustion: Emergency session save

### Quality Metrics
**Data Completeness**:
- Sample coverage: % of expected 60Hz samples present  
- Event coverage: Critical events (SET_START/END) present
- Timeline continuity: Gaps properly explained by events
- Session closure: Proper termination events recorded

**Data Accuracy**:
- Force precision: Maintained at 1 decimal place throughout
- Temporal accuracy: Events aligned with correct samples
- State consistency: Event sequences match training reality
- Compression fidelity: Perfect round-trip reproduction

## Integration Points

### High-Frequency Data Collection Service
**Interface Requirements**:
- Accept force readings at 60Hz with microsecond timestamps
- Emit events through callback interface during collection
- Provide real-time compression progress feedback
- Support session pause/resume without data loss

**State Machine Integration**:
- Event detection logic embedded in collection loop
- Force threshold monitoring for automatic event generation
- App lifecycle monitoring for system events
- User interface event forwarding

### Database Storage Layer
**Storage Format**:
- Compressed data as base64-encoded TEXT field
- Session metadata in structured columns
- Event summary for quick querying without decompression
- Compression statistics for monitoring

**Query Optimization**:
- Event-based filtering without full decompression
- Timeline range queries using embedded timestamps
- Data quality indicators in metadata
- Efficient session listing and preview

### Analytics Engine
**Decompression Interface**:
- Full timeline reconstruction with events
- Filtered decompression (events only, force only)
- Time range extraction without full decompression
- Quality assessment before analytics processing

**Rich Analytics Capabilities**:
- Set-based performance analysis
- Rep success/failure pattern detection
- Rest period optimization insights
- Hand performance comparisons
- Fatigue detection through rep quality degradation

### User Interface Components
**Real-Time Display**:
- Event stream for live session feedback
- Force visualization with event markers
- State machine status display
- Compression efficiency monitoring

**Historical Review**:
- Session timeline with interactive events
- Performance trends across sessions
- Data quality indicators and warnings
- Export capabilities for external analysis

## Future Extensibility

### Registry Expansion Framework
**Event Categories Ready for Addition**:
- **Training Variants**: WARMUP_START, COOLDOWN_BEGIN, TECHNIQUE_FOCUS
- **Device Events**: CALIBRATION_START, BATTERY_LOW, TEMPERATURE_WARNING
- **Advanced Analytics**: FATIGUE_DETECTED, FORM_BREAKDOWN, TARGET_ACHIEVED
- **Social Features**: COACH_NOTE, PEER_COMPARISON, ACHIEVEMENT_UNLOCKED

**Payload Type Extensions**:
- **Multi-value Payloads**: GPS coordinates, device sensor arrays
- **String Payloads**: User notes, voice transcription
- **Binary Payloads**: Sensor snapshots, image references
- **Structured Payloads**: JSON-encoded complex data

### Compression Algorithm Evolution
**Stream Addition Framework**:
- **Stream 3**: Environmental data (temperature, humidity, altitude)
- **Stream 4**: Biometric data (heart rate, skin conductance)
- **Stream N**: Modular stream architecture for arbitrary data types

**Encoding Improvements**:
- **Adaptive Algorithms**: Choose encoding based on data characteristics
- **Machine Learning Optimization**: Predict optimal compression parameters
- **Specialized Encoders**: Custom encoding for specific data patterns
- **Real-time Adaptation**: Adjust compression during session based on patterns

### Analytics Platform Integration
**External System Compatibility**:
- **Sports Science Platforms**: Export to research databases
- **Coaching Tools**: Integration with training management systems
- **Wearable Devices**: Combine with external sensor data
- **Health Platforms**: Integration with fitness tracking ecosystems

**Advanced Analytics Preparation**:
- **Machine Learning Features**: Rich feature extraction from event streams
- **Pattern Recognition**: Automated training technique analysis
- **Predictive Analytics**: Performance forecasting and injury prevention
- **Comparative Analytics**: Population-level training insights

This comprehensive algorithm provides the foundation for rich, efficient training data capture while maintaining flexibility for future enhancements and use cases.