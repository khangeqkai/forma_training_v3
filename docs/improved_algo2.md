# Enhanced Temporal Data Collection with Rest Period Tracking

## Overview
This document outlines the enhanced algorithm for tracking rest periods between effort periods in max pull sessions, while maintaining the efficient dual-stream compression system.

## Current System Limitations
- **Force Data**: Only collected when force > 5kg threshold
- **Missing Rest Data**: Time gaps between efforts are completely lost
- **Timeline Reconstruction**: Assumes continuous 60Hz sampling, which breaks with rest periods

## Enhanced Algorithm Design

### Rest Period Detection
**State Machine:**
- **Effort State**: Force > 5kg (collecting force samples)
- **Rest State**: Force ≤ 5kg (not collecting, but timing the gap)

**Transition Logic:**
```
Effort → Rest: When force drops ≤ 5kg
Rest → Effort: When force rises > 5kg
```

### Data Structure Enhancement

**Current force sample collection:**
```
List<(double force, HandSelection hand)> samples
```

**Enhanced with rest period markers:**
```
Force deltas: [6.2, +0.9, -1.3, -127, 10, -127, +0.0, +0.8]
              [init, delta, delta, REST_START, duration_seconds, REST_END, delta, delta]
```

### Rest Period Encoding

**Magic Delta Values:**
- **Rest Start Marker**: Delta -127kg
- **Rest Duration**: Next delta value contains duration in seconds
- **Rest End Marker**: Delta -127kg

**Why -127kg:**
- Maximum 1-byte varint value (127 = 0x7F)
- Physically impossible delta (no force reading can drop 127kg in 16.67ms)
- Guaranteed unique identifier in delta stream

**Example Session Timeline:**
```
Timeline: Force readings → 10s rest → Force readings
Raw:      [(6.2, LEFT), (7.1, LEFT), (5.8, LEFT)] → [10s gap] → [(5.5, RIGHT)]
Encoded:  [6.2, +0.9, -1.3, -127, 10, -127, +0.0]
```

## Compression Integration

### Dual-Stream Compatibility
**Force Stream (Enhanced):**
- Normal force deltas: Zigzag + Varint encoded
- Rest markers: -127 delta (1 byte each)
- Rest durations: Raw seconds value (1 byte for durations 1-127s)

**Hand Stream (Unchanged):**
- Initial hand: 1 byte
- Change flags: Bit-packed boolean array
- Rest periods inherit previous hand state (no hand tracking during rest)

### Storage Overhead Analysis

**Typical 5-minute max pull session:**
- ~15-20 effort periods
- ~15-20 rest periods
- Rest durations: 5s, 10s, 15s, 8s, 12s...

**Per rest period storage:**
- Rest start marker (-127): 1 byte
- Duration (1-127 seconds): 1 byte  
- Rest end marker (-127): 1 byte
- **Total per rest: 3 bytes**

**Session overhead:**
- 20 rest periods × 3 bytes = 60 bytes
- Current session size: ~1500 bytes
- **Overhead: 4% increase for massive analytical value**

## Timeline Reconstruction

### Enhanced Decompression Algorithm

**Step 1: Decompress force deltas**
```
Deltas: [6.2, +0.9, -1.3, -127, 10, -127, +0.0]
```

**Step 2: Detect rest periods**
```
Parse sequence: force, force, force, REST_START, duration, REST_END, force
```

**Step 3: Reconstruct timeline**
```
Sample 0: 0ms, 6.2kg, LEFT
Sample 1: 16.67ms, 7.1kg, LEFT  
Sample 2: 33.33ms, 5.8kg, LEFT
[10 second rest period: 33.33ms to 10033.33ms]
Sample 3: 10050ms, 5.5kg, RIGHT
```

**Key Insight:** Timeline gaps are explicitly marked and measured, enabling accurate temporal reconstruction.

## Hand Switching During Rest

**Approach: No tracking needed**
- Rest periods are data collection gaps, not data points
- Hand switches during rest are detected when collection resumes
- Hand change flag on first post-rest sample indicates switch occurred during rest
- Timing precision of hand switch is not required for analysis

**Example:**
```
Force: (6.2, LEFT), (7.1, LEFT), [10s rest], (5.5, RIGHT)  
Flags: [LEFT, same, same, same, same, CHANGE]
```

## Edge Cases & Solutions

### Session Boundaries
**Session starts during effort:**
- First reading > 5kg → No rest period before first effort
- Begin data collection immediately

**Session ends during rest:**  
- Don't record incomplete rest period
- Final timeline ends at last effort completion

### Rapid Threshold Crossings
**Problem:** User hovering around 5kg threshold creates noise
**Solution:** Time-based confirmation
- Must stay below 5kg for 500ms minimum to register rest start
- Must stay above 5kg for 200ms minimum to register rest end
- Filters brief threshold oscillations

### Sub-second Rest Periods
**Approach:** Filter as noise
- Rest periods < 1 second are likely threshold noise
- Don't record rest periods shorter than 1 second
- Maintain continuous effort classification

## Implementation Benefits

### Training Insights Unlocked
**Effort/Rest Analysis:**
- Effort:rest ratios over time  
- Average rest duration patterns
- Fatigue detection (increasing rest needs)
- Recovery efficiency metrics

**Performance Tracking:**
- Optimal rest periods for peak performance
- Consistency analysis across sessions
- Evidence-based training recommendations

**Session Quality Metrics:**
- Total effort time vs rest time
- Number of effort periods per session
- Rest period consistency and trends

### Storage Efficiency
- **4% storage increase** for comprehensive rest timing data
- Maintains dual-stream compression efficiency
- Future-proof marker system using impossible delta values

## Validation Strategy

### Compression Ratio Testing
- Compare enhanced vs current compression on identical sessions
- Verify 4% overhead estimate with real session data
- Ensure varint efficiency maintained for rest markers

### Timeline Accuracy Testing  
- Reconstruct enhanced sessions and verify timeline gaps
- Compare reconstructed rest periods with actual measured gaps
- Validate hand switching detection across rest boundaries

### Edge Case Testing
- Test rapid threshold crossing scenarios
- Verify session boundary handling (start/end mid-rest)
- Confirm sub-second rest filtering effectiveness

## Migration Path

### Phase 1: Enhanced Collection Service
- Implement state machine in `HighFrequencyDataCollectionService`
- Add rest period detection and marker insertion
- Maintain backward compatibility with existing compression

### Phase 2: Enhanced Decompression
- Update `DualStreamCompressionService` to handle rest markers
- Implement timeline reconstruction with explicit gaps
- Add rest period extraction for analytics

### Phase 3: Analytics Integration
- Extend `TemporalDataDecoder` for rest period analysis
- Add rest period metrics to session summaries
- Implement effort/rest visualization in charts

This enhanced algorithm transforms max pull sessions from simple force tracking into comprehensive training analysis tools, providing coaches and athletes with unprecedented insights into effort patterns, recovery needs, and performance optimization opportunities.