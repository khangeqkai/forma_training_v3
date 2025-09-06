#!/usr/bin/env python3
"""
Endurance Training Temporal Data Visualizer
Decompresses and visualizes dual-stream compressed endurance training data
(Weight/Side data stream + Rep events stream)
"""

import sys
import tkinter as tk
from tkinter import ttk, scrolledtext, messagebox

# Check for required modules
missing_modules = []
try:
    import matplotlib.pyplot as plt
    from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
except ImportError:
    missing_modules.append("matplotlib")

try:
    import numpy as np
except ImportError:
    missing_modules.append("numpy") 

try:
    import zstandard as zstd
except ImportError:
    missing_modules.append("zstandard")

if missing_modules:
    print("❌ Missing required modules:")
    for module in missing_modules:
        print(f"   - {module}")
    print("\n🔧 To install missing modules, run:")
    print("   pip install matplotlib numpy zstandard")
    input("\nPress Enter to exit...")
    sys.exit(1)

import base64
import struct
from datetime import datetime, timedelta
import json
from typing import List, Tuple, Dict, Optional
from dataclasses import dataclass
from enum import Enum


class HandSelection(Enum):
    LEFT = 0
    RIGHT = 1
    NONE = 2


class RepEventType(Enum):
    REP_START = 0
    REP_SUCCESS = 1
    REP_FAILED = 2
    REP_SKIP = 3
    REP_REST_SKIP = 4
    SET_REST_SKIP = 5


@dataclass
class ForceSample:
    timestamp_ms: float
    force_kg: float
    hand: HandSelection
    
    def __str__(self):
        return f"[{self.timestamp_ms:7.1f}ms] {self.force_kg:5.1f}kg ({self.hand.name})"


@dataclass
class RepEvent:
    sample_number: int
    timestamp_ms: float
    event_type: RepEventType
    
    def __str__(self):
        return f"Rep {self.event_type.name} at sample {self.sample_number} ({self.timestamp_ms:7.1f}ms)"


@dataclass
class RestPeriod:
    start_time_ms: float
    end_time_ms: float
    duration_seconds: float
    
    def __str__(self):
        return f"Rest: {self.duration_seconds:.1f}s ({self.start_time_ms:.1f}-{self.end_time_ms:.1f}ms)"


@dataclass
class DecompressedEnduranceData:
    force_samples: List[ForceSample]
    rep_events: List[RepEvent]
    rest_periods: List[RestPeriod]
    session_stats: Dict
    compression_analysis: Dict  # NEW: Detailed compression breakdown
    sample_rate_hz: int = 60


class OptimizedEnduranceDecompressor:
    """Decompresses Optimized Endurance triple-stream compressed temporal data blobs"""
    
    # Constants from Flutter service
    NOISE_THRESHOLD = 5.0  # kg - below this is treated as 0
    SCALE_FACTOR = 10.0    # Convert to 0.1kg precision
    
    # Force stream tags (force-only, no hand bits)
    TAG_ZERO_RUN = 0x00
    TAG_ACTIVE_SAMPLE = 0x01
    
    # Rep event codes (3-bit) - matches Flutter OptimizedEnduranceCompressionService
    EVENT_REP_START = 0         # ENDURANCE_REP_START (eventId 12)
    EVENT_REP_SUCCESS = 1       # ENDURANCE_REP_SUCCESS (eventId 13)  
    EVENT_REP_FAILED = 2        # ENDURANCE_REP_FAILED (eventId 14)
    EVENT_REP_SKIP = 3          # ENDURANCE_REP_SKIP (eventId 15)
    EVENT_REP_REST_SKIP = 4     # ENDURANCE_REP_REST_SKIP (eventId 16)
    EVENT_SET_REST_SKIP = 5     # ENDURANCE_SET_REST_SKIP (eventId 17)
    
    # Hand codes (2-bit) - matches Flutter service
    HAND_NONE = 0
    HAND_LEFT = 1
    HAND_RIGHT = 2
    
    @staticmethod
    def decompress_blob(blob_data: str) -> Optional[DecompressedEnduranceData]:
        """
        Decompress base64-encoded dual-stream compressed endurance data
        Args:
            blob_data: Base64-encoded GZIP compressed dual-stream binary data
        """
        try:
            # Parse blob data - handle different input formats
            blob_data = blob_data.strip().replace('\n', '').replace(' ', '')
            
            # Debug output
            print(f"🔍 Blob data length: {len(blob_data)}")
            print(f"🔍 First 50 chars: {blob_data[:50]}")
            
            # If it starts with quotes, remove them
            if blob_data.startswith('"') and blob_data.endswith('"'):
                blob_data = blob_data[1:-1]
                print(f"🔍 Removed quotes, new length: {len(blob_data)}")
            
            # Check what format the data is in
            compressed_binary = None
            
            # Check if it starts with \x (hex string format)
            if blob_data.startswith('\\x'):
                try:
                    # Remove \x prefixes and convert to bytes
                    hex_data = blob_data.replace('\\x', '')
                    hex_decoded = bytes.fromhex(hex_data)
                    print(f"✅ Hex string decode successful: {len(hex_decoded)} bytes")
                    
                    # Check if the hex-decoded data is actually base64
                    try:
                        decoded_str = hex_decoded.decode('ascii')
                        # Check if it looks like base64
                        base64_chars = set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=')
                        if all(c in base64_chars for c in decoded_str):
                            print("🔍 Hex-decoded data appears to be base64, attempting base64 decode...")
                            # Fix base64 padding if needed
                            missing_padding = len(decoded_str) % 4
                            if missing_padding:
                                decoded_str += '=' * (4 - missing_padding)
                            compressed_binary = base64.b64decode(decoded_str)
                            print(f"✅ Double-decode successful: {len(compressed_binary)} bytes")
                        else:
                            compressed_binary = hex_decoded
                    except (UnicodeDecodeError, Exception):
                        # Not ASCII or not base64, use hex-decoded data as-is
                        compressed_binary = hex_decoded
                        
                except Exception as hex_error:
                    print(f"❌ Hex string decode failed: {hex_error}")
            else:
                # Check if it's base64 (contains base64 characters and proper length)
                base64_chars = set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=')
                is_base64_like = all(c in base64_chars for c in blob_data) and (len(blob_data) % 4 == 0 or blob_data.endswith('='))
                
                if is_base64_like:
                    try:
                        # Fix base64 padding if needed
                        missing_padding = len(blob_data) % 4
                        if missing_padding:
                            blob_data += '=' * (4 - missing_padding)
                        
                        compressed_binary = base64.b64decode(blob_data)
                        print(f"✅ Base64 decode successful: {len(compressed_binary)} bytes")
                    except Exception as base64_error:
                        print(f"❌ Base64 decode failed: {base64_error}")
                
                # If base64 failed, try plain hex
                if compressed_binary is None and all(c in '0123456789ABCDEFabcdef' for c in blob_data):
                    try:
                        compressed_binary = bytes.fromhex(blob_data)
                        print(f"✅ Plain hex decode successful: {len(compressed_binary)} bytes")
                    except Exception as hex_error:
                        print(f"❌ Plain hex decode failed: {hex_error}")
            
            if compressed_binary is None:
                print(f"❌ Failed to decode blob data (tried hex string, base64, and plain hex)")
                return None
            
            # Decoded data should be Zstd compressed
            print(f"🔍 Decoded data first 10 bytes: {compressed_binary[:10]}")
            print(f"🔍 Decoded data as hex: {compressed_binary[:10].hex()}")
            
            # Check if data is Zstd compressed or raw dual-stream
            # Zstd magic number is 0xFD2FB528 (little-endian: 28B52FFD)
            if len(compressed_binary) >= 4 and compressed_binary[:4] == b'\x28\xB5\x2F\xFD':
                print("🔍 Attempting Zstd decompression...")
                try:
                    dctx = zstd.ZstdDecompressor()
                    binary_stream = dctx.decompress(compressed_binary)
                    print(f"✅ Zstd decompress successful: {len(binary_stream)} bytes")
                    print(f"🔍 Dual-stream first 10 bytes: {binary_stream[:10]}")
                    print(f"🔍 Dual-stream as hex: {binary_stream[:10].hex()}")
                except Exception as zstd_error:
                    print(f"❌ Zstd decompress failed: {zstd_error}")
                    return None
            else:
                print("🔍 Data appears to be raw dual-stream (no Zstd compression)")
                binary_stream = compressed_binary
            
            # Split triple-stream format (force + hand switches + events)
            force_stream, hand_switch_stream, event_stream = OptimizedEnduranceDecompressor._split_triple_stream(binary_stream)
            if force_stream is None:
                print("❌ Failed to split triple-stream format")
                return None
            
            # Decompress force-only data stream 
            forces = OptimizedEnduranceDecompressor._decompress_force_stream(force_stream)
            if not forces:
                print("❌ Failed to decompress force stream")
                return None
            
            # Decompress hand switch stream
            hands = OptimizedEnduranceDecompressor._decompress_hand_switch_stream(hand_switch_stream, len(forces))
            if len(hands) != len(forces):
                print("⚠️ Hand data length mismatch, padding with NONE")
                hands.extend([HandSelection.NONE] * (len(forces) - len(hands)))
            
            # Combine force + hand data
            samples = []
            for i, force in enumerate(forces):
                hand = hands[i] if i < len(hands) else HandSelection.NONE
                timestamp_ms = i * (1000.0 / 60.0)  # 60Hz
                samples.append(ForceSample(
                    timestamp_ms=timestamp_ms,
                    force_kg=force,
                    hand=hand
                ))
            
            # Decompress event stream (rep events)
            events = OptimizedEnduranceDecompressor._decompress_event_stream(event_stream, len(samples))
            
            # Extract rest periods from zero sequences
            rest_periods = OptimizedEnduranceDecompressor._extract_rest_periods(samples)
            
            # Calculate session statistics
            stats = OptimizedEnduranceDecompressor._calculate_stats(samples, events, rest_periods)
            
            print(f"✅ Decompressed: {len(samples)} force samples, {len(events)} rep events, {len(rest_periods)} rest periods")
            
            # Create comprehensive compression analysis
            compression_analysis = OptimizedEnduranceDecompressor._create_compression_analysis(
                original_blob_size=len(compressed_binary),
                decompressed_size=len(binary_stream),
                force_stream_size=len(force_stream),
                hand_switch_stream_size=len(hand_switch_stream),
                event_stream_size=len(event_stream),
                samples=samples,
                events=events
            )
            
            return DecompressedEnduranceData(
                force_samples=samples,
                rep_events=events,
                rest_periods=rest_periods,
                session_stats=stats,
                compression_analysis=compression_analysis
            )
            
        except Exception as e:
            print(f"❌ Decompression error: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _split_triple_stream(binary_stream: bytes) -> Tuple[Optional[bytes], Optional[bytes], Optional[bytes]]:
        """Split the triple-stream format: [4-byte force length][4-byte hand switch length][force data][hand switch data][event data]"""
        try:
            if len(binary_stream) < 8:
                print(f"❌ Binary stream too short for triple-stream: {len(binary_stream)} bytes")
                return None, None, None
            
            # Debug: show first few bytes
            print(f"🔍 [Triple-Stream] First 16 bytes: {binary_stream[:16].hex()}")
            
            # Read stream length prefixes (4 bytes each, little-endian uint32)
            force_length = struct.unpack('<I', binary_stream[:4])[0]
            hand_switch_length = struct.unpack('<I', binary_stream[4:8])[0]
            
            print(f"📊 [Triple-Stream] Force data length: {force_length} bytes")
            print(f"📊 [Triple-Stream] Hand switch data length: {hand_switch_length} bytes")
            print(f"📊 [Triple-Stream] Total stream length: {len(binary_stream)} bytes")
            
            # Sanity check
            expected_min_length = 8 + force_length + hand_switch_length
            if len(binary_stream) < expected_min_length:
                print(f"❌ Binary stream truncated. Expected at least {expected_min_length}, got {len(binary_stream)}")
                return None, None, None
            
            # Split streams
            force_stream = binary_stream[8:8 + force_length]
            hand_switch_stream = binary_stream[8 + force_length:8 + force_length + hand_switch_length]
            event_stream = binary_stream[8 + force_length + hand_switch_length:]
            
            print(f"📊 [Triple-Stream] Split successful: {len(force_stream)} force + {len(hand_switch_stream)} hand switch + {len(event_stream)} event bytes")
            return force_stream, hand_switch_stream, event_stream
            
        except Exception as e:
            print(f"❌ [Triple-Stream] Split failed: {e}")
            return None, None, None
    
    @staticmethod
    def _decompress_force_stream(force_stream: bytes) -> Optional[List[float]]:
        """Decompress force-only data stream (NO hand data) using RLE+Delta"""
        try:
            forces = []
            offset = 0
            last_active_value = 0
            
            print(f"📊 [Force-Stream] Decompressing {len(force_stream)} bytes")
            
            while offset < len(force_stream):
                if offset >= len(force_stream):
                    break
                    
                tag = force_stream[offset]
                offset += 1
                
                if tag == OptimizedEnduranceDecompressor.TAG_ZERO_RUN:
                    # Read run length
                    run_length, offset = OptimizedEnduranceDecompressor._read_varint(force_stream, offset)
                    
                    # Emit N zero samples
                    for i in range(run_length):
                        forces.append(0.0)
                        
                elif tag == OptimizedEnduranceDecompressor.TAG_ACTIVE_SAMPLE:
                    # Read zigzag delta (NO hand bit - pure force)
                    zigzag_delta, offset = OptimizedEnduranceDecompressor._read_varint(force_stream, offset)
                    delta = OptimizedEnduranceDecompressor._zigzag_decode(zigzag_delta)
                    
                    # Reconstruct value
                    value = last_active_value + delta
                    last_active_value = value
                    
                    # Convert back to kg
                    force_kg = value / OptimizedEnduranceDecompressor.SCALE_FACTOR
                    forces.append(force_kg)
                    
                else:
                    print(f"⚠️ [Force-Stream] Unknown tag: 0x{tag:02x} at offset {offset-1}")
                    print(f"🔍 [Force-Stream] Trying to continue parsing...")
                    continue
            
            print(f"📊 [Force-Stream] Decompressed {len(forces)} force values")
            return forces
            
        except Exception as e:
            print(f"❌ [Force-Stream] Decompression failed: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _decompress_hand_switch_stream(hand_switch_stream: bytes, sample_count: int) -> List[HandSelection]:
        """Decompress hand switch stream (only changes, not every sample)"""
        try:
            if not hand_switch_stream or sample_count == 0:
                print(f"📊 [Hand-Switch] Empty stream, returning all NONE hands")
                return [HandSelection.NONE] * sample_count
            
            hands = []
            offset = 0
            
            print(f"📊 [Hand-Switch] Decompressing {len(hand_switch_stream)} bytes for {sample_count} samples")
            
            # Read initial hand (1 byte)
            if offset >= len(hand_switch_stream):
                print(f"⚠️ [Hand-Switch] No initial hand data")
                return [HandSelection.NONE] * sample_count
                
            initial_hand_code = hand_switch_stream[offset]
            offset += 1
            current_hand = OptimizedEnduranceDecompressor._code_to_hand(initial_hand_code)
            
            print(f"📊 [Hand-Switch] Initial hand: {current_hand.name}")
            
            # Read switch count
            if offset >= len(hand_switch_stream):
                # No switches, all samples use initial hand
                print(f"📊 [Hand-Switch] No switches, all {sample_count} samples use {current_hand.name}")
                return [current_hand] * sample_count
            
            switch_count, offset = OptimizedEnduranceDecompressor._read_varint(hand_switch_stream, offset)
            print(f"📊 [Hand-Switch] Switch count: {switch_count}")
            
            # Reconstruct hand sequence with switches
            current_sample = 0
            last_switch_index = 0
            
            for switch_index in range(switch_count):
                if offset >= len(hand_switch_stream):
                    print(f"⚠️ [Hand-Switch] Truncated at switch {switch_index}")
                    break
                    
                # Read packed switch data
                packed, offset = OptimizedEnduranceDecompressor._read_varint(hand_switch_stream, offset)
                
                # Extract delta index and new hand code
                delta_index = packed >> 2
                hand_code = packed & 0x3
                switch_sample = last_switch_index + delta_index
                
                # Fill samples with current hand up to switch point
                while current_sample < switch_sample and len(hands) < sample_count:
                    hands.append(current_hand)
                    current_sample += 1
                
                # Switch to new hand
                current_hand = OptimizedEnduranceDecompressor._code_to_hand(hand_code)
                last_switch_index = switch_sample
                
                print(f"📊 [Hand-Switch] Switch {switch_index+1}: to {current_hand.name} at sample {switch_sample}")
            
            # Fill remaining samples with final hand
            while len(hands) < sample_count:
                hands.append(current_hand)
            
            print(f"📊 [Hand-Switch] Reconstructed {len(hands)} hand selections")
            return hands
            
        except Exception as e:
            print(f"❌ [Hand-Switch] Decompression failed: {e}")
            import traceback
            traceback.print_exc()
            return [HandSelection.NONE] * sample_count
    
    @staticmethod
    def _code_to_hand(code: int) -> HandSelection:
        """Convert 2-bit hand code to HandSelection"""
        if code == OptimizedEnduranceDecompressor.HAND_LEFT:
            return HandSelection.LEFT
        elif code == OptimizedEnduranceDecompressor.HAND_RIGHT:
            return HandSelection.RIGHT
        else:
            return HandSelection.NONE
    
    @staticmethod
    def _decompress_event_stream(event_stream: bytes, total_samples: int) -> List[RepEvent]:
        """Decompress event stream (rep events) using delta encoding"""
        try:
            events = []
            offset = 0
            last_sample_number = 0
            sample_interval_ms = 1000.0 / 60.0  # 60Hz = 16.67ms per sample
            
            print(f"📊 [Event-Stream] Decompressing {len(event_stream)} bytes")
            
            while offset < len(event_stream):
                if offset >= len(event_stream):
                    break
                
                # Read packed event data
                packed, offset = OptimizedEnduranceDecompressor._read_varint(event_stream, offset)
                
                # Extract delta and event code (3-bit event code)
                delta_samples = packed >> 3
                event_code = packed & 0b111
                
                # Calculate absolute sample number
                current_sample = last_sample_number + delta_samples
                last_sample_number = current_sample
                
                # Convert to event type (matches Flutter event code mapping)
                event_type_map = {
                    OptimizedEnduranceDecompressor.EVENT_REP_START: RepEventType.REP_START,           # 0 → START
                    OptimizedEnduranceDecompressor.EVENT_REP_SUCCESS: RepEventType.REP_SUCCESS,       # 1 → SUCCESS
                    OptimizedEnduranceDecompressor.EVENT_REP_FAILED: RepEventType.REP_FAILED,         # 2 → FAILED
                    OptimizedEnduranceDecompressor.EVENT_REP_SKIP: RepEventType.REP_SKIP,             # 3 → SKIP
                    OptimizedEnduranceDecompressor.EVENT_REP_REST_SKIP: RepEventType.REP_REST_SKIP,   # 4 → REST_SKIP
                    OptimizedEnduranceDecompressor.EVENT_SET_REST_SKIP: RepEventType.SET_REST_SKIP,   # 5 → SET_REST_SKIP
                }
                
                event_type = event_type_map.get(event_code)
                if event_type is None:
                    print(f"⚠️ [Event-Stream] Unknown event code: {event_code}")
                    continue
                
                # Calculate timestamp
                timestamp_ms = current_sample * sample_interval_ms
                
                events.append(RepEvent(
                    sample_number=current_sample,
                    timestamp_ms=timestamp_ms,
                    event_type=event_type
                ))
            
            print(f"📊 [Event-Stream] Decompressed {len(events)} events")
            return events
            
        except Exception as e:
            print(f"❌ [Event-Stream] Decompression failed: {e}")
            import traceback
            traceback.print_exc()
            return []
    
    @staticmethod
    def _extract_rest_periods(samples: List[ForceSample]) -> List[RestPeriod]:
        """Extract rest periods from zero sequences in the data"""
        rest_periods = []
        rest_start_ms = None
        
        for sample in samples:
            if sample.force_kg == 0.0:
                # Start of rest period
                if rest_start_ms is None:
                    rest_start_ms = sample.timestamp_ms
            else:
                # End of rest period
                if rest_start_ms is not None:
                    duration_seconds = (sample.timestamp_ms - rest_start_ms) / 1000.0
                    if duration_seconds > 0:
                        rest_periods.append(RestPeriod(
                            start_time_ms=rest_start_ms,
                            end_time_ms=sample.timestamp_ms,
                            duration_seconds=duration_seconds
                        ))
                    rest_start_ms = None
        
        # Handle trailing rest period
        if rest_start_ms is not None and samples:
            duration_seconds = (samples[-1].timestamp_ms - rest_start_ms) / 1000.0
            if duration_seconds > 0:
                rest_periods.append(RestPeriod(
                    start_time_ms=rest_start_ms,
                    end_time_ms=samples[-1].timestamp_ms,
                    duration_seconds=duration_seconds
                ))
        
        print(f"📊 [Rest] Extracted {len(rest_periods)} rest periods")
        return rest_periods
    
    @staticmethod
    def _calculate_stats(samples: List[ForceSample], events: List[RepEvent], rest_periods: List[RestPeriod]) -> Dict:
        """Calculate session statistics including rep analysis"""
        if not samples:
            return {}
        
        # Filter active samples (force > 0)
        active_samples = [s for s in samples if s.force_kg > 0]
        left_samples = [s for s in active_samples if s.hand == HandSelection.LEFT]
        right_samples = [s for s in active_samples if s.hand == HandSelection.RIGHT]
        
        # Basic stats
        total_duration_s = samples[-1].timestamp_ms / 1000.0 if samples else 0
        total_rest_s = sum(rp.duration_seconds for rp in rest_periods)
        total_effort_s = total_duration_s - total_rest_s
        
        # Force stats
        all_forces = [s.force_kg for s in active_samples]
        left_forces = [s.force_kg for s in left_samples]
        right_forces = [s.force_kg for s in right_samples]
        
        # Rep event stats
        rep_starts = [e for e in events if e.event_type == RepEventType.REP_START]
        rep_successes = [e for e in events if e.event_type == RepEventType.REP_SUCCESS]
        rep_skips = [e for e in events if e.event_type == RepEventType.REP_SKIP]
        rep_fails = [e for e in events if e.event_type == RepEventType.REP_FAILED]
        rep_rest_skips = [e for e in events if e.event_type == RepEventType.REP_REST_SKIP]
        set_rest_skips = [e for e in events if e.event_type == RepEventType.SET_REST_SKIP]
        
        total_reps = len(rep_starts)
        successful_reps = len(rep_successes)
        skipped_reps = len(rep_skips)
        failed_reps = len(rep_fails)
        rep_rest_skipped = len(rep_rest_skips)
        set_rest_skipped = len(set_rest_skips)
        
        success_rate = (successful_reps / total_reps * 100) if total_reps > 0 else 0
        completion_rate = ((successful_reps + failed_reps) / total_reps * 100) if total_reps > 0 else 0
        
        return {
            'total_samples': len(samples),
            'active_samples': len(active_samples),
            'zero_samples': len(samples) - len(active_samples),
            'left_samples': len(left_samples),
            'right_samples': len(right_samples),
            
            'total_duration_s': total_duration_s,
            'total_effort_s': total_effort_s,
            'total_rest_s': total_rest_s,
            'effort_percentage': (total_effort_s / total_duration_s * 100) if total_duration_s > 0 else 0,
            
            'max_force_overall': max(all_forces) if all_forces else 0,
            'avg_force_overall': sum(all_forces) / len(all_forces) if all_forces else 0,
            'max_force_left': max(left_forces) if left_forces else 0,
            'max_force_right': max(right_forces) if right_forces else 0,
            'avg_force_left': sum(left_forces) / len(left_forces) if left_forces else 0,
            'avg_force_right': sum(right_forces) / len(right_forces) if right_forces else 0,
            
            'rest_periods_count': len(rest_periods),
            'avg_rest_duration_s': total_rest_s / len(rest_periods) if rest_periods else 0,
            'effort_periods': len(rest_periods) + 1 if rest_periods else 1,
            
            # Rep event stats
            'total_reps': total_reps,
            'successful_reps': successful_reps,
            'skipped_reps': skipped_reps,
            'failed_reps': failed_reps,
            'rep_rest_skipped': rep_rest_skipped,
            'set_rest_skipped': set_rest_skipped,
            'success_rate': success_rate,
            'completion_rate': completion_rate,
            'total_events': len(events),
        }
    
    @staticmethod
    def _read_varint(data: bytes, offset: int) -> Tuple[int, int]:
        """Read variable-length integer"""
        if offset >= len(data):
            return 0, offset
            
        value = 0
        shift = 0
        current_offset = offset
        
        while current_offset < len(data):
            byte = data[current_offset]
            value |= (byte & 0x7F) << shift
            current_offset += 1
            
            if (byte & 0x80) == 0:
                break
            shift += 7
            
            if shift >= 64:  # Prevent infinite loops
                print(f"⚠️ Varint too long at offset {offset}")
                break
        
        return value, current_offset
    
    @staticmethod
    def _zigzag_decode(value: int) -> int:
        """Decode zigzag-encoded integer"""
        return value // 2 if value % 2 == 0 else -((value + 1) // 2)
    
    @staticmethod
    def _create_compression_analysis(
        original_blob_size: int,
        decompressed_size: int, 
        force_stream_size: int,
        hand_switch_stream_size: int,
        event_stream_size: int,
        samples: List[ForceSample],
        events: List[RepEvent]
    ) -> Dict:
        """Create detailed compression analysis showing data breakdown across all three streams"""
        
        # Calculate basic compression metrics
        total_stream_size = force_stream_size + hand_switch_stream_size + event_stream_size
        overall_compression_ratio = (1 - (original_blob_size / decompressed_size)) * 100 if decompressed_size > 0 else 0
        zstd_compression_ratio = (1 - (original_blob_size / total_stream_size)) * 100 if total_stream_size > 0 else 0
        
        # Analyze force data
        active_samples = [s for s in samples if s.force_kg > 0]
        zero_samples = [s for s in samples if s.force_kg == 0]
        
        # Estimate uncompressed sizes for comparison
        # Each sample would be: 8 bytes (timestamp) + 4 bytes (force) + 1 byte (hand) = 13 bytes
        uncompressed_force_size = len(samples) * 13
        force_compression_ratio = (1 - (force_stream_size / uncompressed_force_size)) * 100 if uncompressed_force_size > 0 else 0
        
        # Analyze hand switches
        hand_switches = 0
        prev_hand = HandSelection.NONE
        for sample in samples:
            if sample.hand != prev_hand:
                hand_switches += 1
                prev_hand = sample.hand
        
        # Hand switch efficiency: old method would use 1 bit per sample = len(samples) bits
        old_hand_bits = len(samples)  # 1 bit per sample
        old_hand_bytes = (old_hand_bits + 7) // 8  # round up to bytes
        hand_compression_ratio = (1 - (hand_switch_stream_size / old_hand_bytes)) * 100 if old_hand_bytes > 0 else 0
        
        # Event stream analysis
        event_types_count = {}
        for event in events:
            event_type_name = event.event_type.name
            event_types_count[event_type_name] = event_types_count.get(event_type_name, 0) + 1
        
        # Calculate data density metrics
        zero_percentage = (len(zero_samples) / len(samples)) * 100 if samples else 0
        active_percentage = (len(active_samples) / len(samples)) * 100 if samples else 0
        hand_switch_frequency = (hand_switches / len(samples)) * 100 if samples else 0
        
        return {
            # Overall compression metrics
            'original_blob_size_bytes': original_blob_size,
            'decompressed_size_bytes': decompressed_size,
            'overall_compression_ratio_percent': round(overall_compression_ratio, 2),
            'zstd_layer_compression_ratio_percent': round(zstd_compression_ratio, 2),
            
            # Stream size breakdown
            'total_stream_size_bytes': total_stream_size,
            'force_stream_size_bytes': force_stream_size,
            'hand_switch_stream_size_bytes': hand_switch_stream_size,
            'event_stream_size_bytes': event_stream_size,
            
            # Stream percentages
            'force_stream_percentage': round((force_stream_size / total_stream_size) * 100, 1) if total_stream_size > 0 else 0,
            'hand_switch_stream_percentage': round((hand_switch_stream_size / total_stream_size) * 100, 1) if total_stream_size > 0 else 0,
            'event_stream_percentage': round((event_stream_size / total_stream_size) * 100, 1) if total_stream_size > 0 else 0,
            
            # Force data analysis
            'total_force_samples': len(samples),
            'active_force_samples': len(active_samples),
            'zero_force_samples': len(zero_samples),
            'zero_reading_percentage': round(zero_percentage, 1),
            'active_reading_percentage': round(active_percentage, 1),
            'estimated_uncompressed_force_size_bytes': uncompressed_force_size,
            'force_compression_ratio_percent': round(force_compression_ratio, 2),
            
            # Hand tracking analysis
            'total_hand_switches': hand_switches,
            'hand_switch_frequency_percent': round(hand_switch_frequency, 2),
            'old_method_hand_size_bytes': old_hand_bytes,
            'hand_compression_improvement_percent': round(hand_compression_ratio, 2),
            'hand_switch_savings_bytes': old_hand_bytes - hand_switch_stream_size,
            
            # Event stream analysis
            'total_events': len(events),
            'event_types_breakdown': event_types_count,
            'events_per_minute': round((len(events) / (len(samples) / (60 * 60))) * 60, 1) if samples else 0,  # 60Hz sampling
            
            # Efficiency metrics
            'bytes_per_minute': round(original_blob_size / (len(samples) / (60 * 60)), 1) if samples else 0,
            'compression_efficiency_score': round((decompressed_size / original_blob_size), 1) if original_blob_size > 0 else 0,
        }


class EnduranceVisualizerApp:
    """Main GUI application for visualizing endurance temporal data"""
    
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("OPTIMIZED Endurance Training Temporal Data Visualizer (Triple-Stream)")
        self.root.geometry("1400x900")
        
        self.data: Optional[DecompressedEnduranceData] = None
        self.setup_ui()
    
    def setup_ui(self):
        """Setup the user interface"""
        # Main frame
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Input section
        input_frame = ttk.LabelFrame(main_frame, text="OPTIMIZED Endurance Temporal Data Blob Input (Triple-Stream)", padding=10)
        input_frame.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Label(input_frame, text="Paste OPTIMIZED endurance temporal data blob (base64, Zstd+Triple-Stream compressed):").pack(anchor=tk.W)
        
        self.blob_entry = scrolledtext.ScrolledText(input_frame, height=4, width=80)
        self.blob_entry.pack(fill=tk.X, pady=5)
        
        button_frame = ttk.Frame(input_frame)
        button_frame.pack(fill=tk.X)
        
        ttk.Button(button_frame, text="Analyze OPTIMIZED Endurance Data", command=self.analyze_blob).pack(side=tk.LEFT)
        ttk.Button(button_frame, text="Clear", command=self.clear_input).pack(side=tk.LEFT, padx=(5, 0))
        
        # Results frame
        results_frame = ttk.Frame(main_frame)
        results_frame.pack(fill=tk.BOTH, expand=True)
        
        # Notebook for tabs
        self.notebook = ttk.Notebook(results_frame)
        self.notebook.pack(fill=tk.BOTH, expand=True)
        
        # Setup tabs
        self.setup_overview_tab()
        self.setup_force_chart_tab()
        self.setup_rep_analysis_tab()
        self.setup_rest_analysis_tab()
        self.setup_samples_tab()
    
    def setup_overview_tab(self):
        """Setup overview tab"""
        self.overview_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.overview_frame, text="Overview")
        
        self.overview_text = scrolledtext.ScrolledText(self.overview_frame, height=20)
        self.overview_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
    
    def setup_force_chart_tab(self):
        """Setup force data chart tab"""
        self.chart_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.chart_frame, text="Force Over Time")
        
        # Matplotlib figure with comprehensive force chart
        self.fig, self.ax_force = plt.subplots(1, 1, figsize=(12, 8))
        self.canvas = FigureCanvasTkAgg(self.fig, self.chart_frame)
        self.canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def setup_rep_analysis_tab(self):
        """Setup rep events analysis tab"""
        self.rep_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.rep_frame, text="Rep Analysis")
        
        # Rep events analysis charts
        self.rep_fig, ((self.ax_success_rate, self.ax_rep_timeline), 
                      (self.ax_rep_distribution, self.ax_rep_intervals)) = plt.subplots(2, 2, figsize=(12, 8))
        self.rep_canvas = FigureCanvasTkAgg(self.rep_fig, self.rep_frame)
        self.rep_canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def setup_rest_analysis_tab(self):
        """Setup rest periods analysis tab"""
        self.rest_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.rest_frame, text="Rest Analysis")
        
        # Rest period histogram
        self.rest_fig, (self.ax_hist, self.ax_timeline) = plt.subplots(2, 1, figsize=(12, 6))
        self.rest_canvas = FigureCanvasTkAgg(self.rest_fig, self.rest_frame)
        self.rest_canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def setup_samples_tab(self):
        """Setup raw samples tab"""
        self.samples_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.samples_frame, text="Raw Data")
        
        # Tabbed view for different raw data views
        samples_notebook = ttk.Notebook(self.samples_frame)
        samples_notebook.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Combined timeline tab
        combined_tab = ttk.Frame(samples_notebook)
        samples_notebook.add(combined_tab, text="Combined Timeline")
        self.combined_text = scrolledtext.ScrolledText(combined_tab, height=20, font=("Courier", 9))
        self.combined_text.pack(fill=tk.BOTH, expand=True)
        
        # Force samples tab
        samples_tab = ttk.Frame(samples_notebook)
        samples_notebook.add(samples_tab, text="Force Samples")
        self.samples_text = scrolledtext.ScrolledText(samples_tab, height=20, font=("Courier", 9))
        self.samples_text.pack(fill=tk.BOTH, expand=True)
        
        # Rep events tab
        events_tab = ttk.Frame(samples_notebook)
        samples_notebook.add(events_tab, text="Rep Events")
        self.events_text = scrolledtext.ScrolledText(events_tab, height=20, font=("Courier", 9))
        self.events_text.pack(fill=tk.BOTH, expand=True)
    
    def analyze_blob(self):
        """Analyze the input blob data"""
        blob_data = self.blob_entry.get("1.0", tk.END).strip()
        
        if not blob_data:
            messagebox.showerror("Error", "Please paste endurance temporal data blob")
            return
        
        try:
            # Try to decompress
            self.data = OptimizedEnduranceDecompressor.decompress_blob(blob_data)
            
            if not self.data:
                messagebox.showerror("Error", "Failed to decompress endurance blob data")
                return
            
            # Update all tabs
            self.update_overview()
            self.update_force_chart()
            self.update_rep_analysis()
            self.update_rest_analysis()
            self.update_samples()
            
            messagebox.showinfo("Success", f"Successfully analyzed endurance data!\n"
                              f"Force samples: {len(self.data.force_samples):,}\n"
                              f"Rep events: {len(self.data.rep_events)}\n"
                              f"Rest periods: {len(self.data.rest_periods)}\n"
                              f"Session duration: {self.data.session_stats.get('total_duration_s', 0):.1f}s")
            
        except Exception as e:
            messagebox.showerror("Error", f"Analysis failed: {str(e)}")
    
    def update_overview(self):
        """Update overview tab"""
        if not self.data:
            return
        
        overview = []
        overview.append("=== OPTIMIZED ENDURANCE TRAINING SESSION ANALYSIS (Hand-Switch-Only) ===\n")
        
        stats = self.data.session_stats
        samples = self.data.force_samples
        events = self.data.rep_events
        rest_periods = self.data.rest_periods
        
        # Basic session info
        overview.append(f"📊 SESSION OVERVIEW:")
        overview.append(f"  • Total duration: {stats.get('total_duration_s', 0):.1f} seconds")
        overview.append(f"  • Effort time: {stats.get('total_effort_s', 0):.1f}s ({stats.get('effort_percentage', 0):.1f}%)")
        overview.append(f"  • Rest time: {stats.get('total_rest_s', 0):.1f}s")
        overview.append(f"  • Effort periods: {stats.get('effort_periods', 0)}")
        overview.append("")
        
        # Compression analysis
        if hasattr(self.data, 'compression_analysis') and self.data.compression_analysis:
            ca = self.data.compression_analysis
            overview.append(f"🗜️ COMPRESSION ANALYSIS (Triple-Stream):")
            overview.append(f"  • Original blob size: {ca.get('original_blob_size_bytes', 0):,} bytes")
            overview.append(f"  • Decompressed size: {ca.get('decompressed_size_bytes', 0):,} bytes")
            overview.append(f"  • Overall compression: {ca.get('overall_compression_ratio_percent', 0):.1f}% space saved")
            overview.append(f"  • Zstd layer compression: {ca.get('zstd_layer_compression_ratio_percent', 0):.1f}%")
            overview.append("")
            
            overview.append(f"📊 THREE-STREAM BREAKDOWN:")
            overview.append(f"  • Total stream size: {ca.get('total_stream_size_bytes', 0):,} bytes")
            overview.append(f"  • Force stream: {ca.get('force_stream_size_bytes', 0):,} bytes ({ca.get('force_stream_percentage', 0):.1f}%)")
            overview.append(f"  • Hand switches: {ca.get('hand_switch_stream_size_bytes', 0):,} bytes ({ca.get('hand_switch_stream_percentage', 0):.1f}%)")
            overview.append(f"  • Events: {ca.get('event_stream_size_bytes', 0):,} bytes ({ca.get('event_stream_percentage', 0):.1f}%)")
            overview.append("")
            
            overview.append(f"🔍 ZERO VS ACTIVE READINGS:")
            overview.append(f"  • Active readings: {ca.get('active_reading_percentage', 0):.1f}% of samples")
            overview.append(f"  • Zero readings: {ca.get('zero_reading_percentage', 0):.1f}% of samples")
            overview.append(f"  • Force compression: {ca.get('force_compression_ratio_percent', 0):.1f}% vs uncompressed")
            overview.append(f"  • Estimated uncompressed: {ca.get('estimated_uncompressed_force_size_bytes', 0):,} bytes")
            overview.append("")
            
            overview.append(f"🖐️ HAND SWITCH OPTIMIZATION:")
            overview.append(f"  • Total hand switches: {ca.get('total_hand_switches', 0):,}")
            overview.append(f"  • Hand switch frequency: {ca.get('hand_switch_frequency_percent', 0):.2f}% of samples")
            overview.append(f"  • Old method size: {ca.get('old_method_hand_size_bytes', 0):,} bytes (1-bit per sample)")
            overview.append(f"  • New method improvement: {ca.get('hand_compression_improvement_percent', 0):.1f}% space saved")
            overview.append(f"  • Hand tracking savings: {ca.get('hand_switch_savings_bytes', 0):,} bytes")
            overview.append("")
            
            if ca.get('event_types_breakdown'):
                overview.append(f"⚡ EVENT STREAM DETAILS:")
                overview.append(f"  • Events per minute: {ca.get('events_per_minute', 0):.1f}")
                overview.append(f"  • Event breakdown:")
                for event_type, count in ca.get('event_types_breakdown', {}).items():
                    overview.append(f"    - {event_type}: {count}")
                overview.append("")
            
            overview.append(f"📈 EFFICIENCY METRICS:")
            overview.append(f"  • Data rate: {ca.get('bytes_per_minute', 0):.1f} bytes/minute")
            overview.append(f"  • Compression efficiency: {ca.get('compression_efficiency_score', 0):.1f}x size reduction")
            overview.append("")
        
        # Rep performance stats
        overview.append(f"🎯 REP PERFORMANCE:")
        overview.append(f"  • Total reps attempted: {stats.get('total_reps', 0)}")
        overview.append(f"  • Successful reps: {stats.get('successful_reps', 0)}")
        overview.append(f"  • Failed reps: {stats.get('failed_reps', 0)}")
        overview.append(f"  • Skipped reps: {stats.get('skipped_reps', 0)}")
        overview.append(f"  • Rep rest periods skipped: {stats.get('rep_rest_skipped', 0)}")
        overview.append(f"  • Set rest periods skipped: {stats.get('set_rest_skipped', 0)}")
        overview.append(f"  • Success rate: {stats.get('success_rate', 0):.1f}%")
        overview.append(f"  • Completion rate: {stats.get('completion_rate', 0):.1f}%")
        overview.append(f"  • Total events: {stats.get('total_events', 0)}")
        overview.append("")
        
        # Force data stats
        overview.append(f"🏋️ FORCE DATA:")
        overview.append(f"  • Total samples: {stats.get('total_samples', 0):,} ({stats.get('total_samples', 0) // 60:.0f}s at 60Hz)")
        overview.append(f"  • Active samples: {stats.get('active_samples', 0):,}")
        overview.append(f"  • Zero/rest samples: {stats.get('zero_samples', 0):,}")
        overview.append("")
        
        # Force values
        overview.append(f"💪 FORCE VALUES:")
        overview.append(f"  • Overall max: {stats.get('max_force_overall', 0):.1f} kg")
        overview.append(f"  • Left hand max: {stats.get('max_force_left', 0):.1f} kg")
        overview.append(f"  • Right hand max: {stats.get('max_force_right', 0):.1f} kg")
        overview.append("")
        
        # Average force
        overview.append(f"📈 AVERAGE FORCE (active samples only):")
        overview.append(f"  • Overall average: {stats.get('avg_force_overall', 0):.1f} kg")
        overview.append(f"  • Left hand average: {stats.get('avg_force_left', 0):.1f} kg")
        overview.append(f"  • Right hand average: {stats.get('avg_force_right', 0):.1f} kg")
        overview.append("")
        
        # Hand distribution
        left_samples = stats.get('left_samples', 0)
        right_samples = stats.get('right_samples', 0)
        active_total = left_samples + right_samples
        if active_total > 0:
            overview.append(f"👐 HAND DISTRIBUTION:")
            overview.append(f"  • Left hand: {left_samples:,} samples ({100*left_samples/active_total:.1f}%)")
            overview.append(f"  • Right hand: {right_samples:,} samples ({100*right_samples/active_total:.1f}%)")
            overview.append("")
        
        # Rest periods
        if rest_periods:
            overview.append(f"💤 REST PERIODS:")
            overview.append(f"  • Number of rest periods: {len(rest_periods)}")
            overview.append(f"  • Average rest duration: {stats.get('avg_rest_duration_s', 0):.1f}s")
            overview.append(f"  • Total rest time: {stats.get('total_rest_s', 0):.1f}s")
            overview.append("")
            
            # List individual rest periods
            overview.append(f"  Rest period details:")
            for i, rest in enumerate(rest_periods[:10]):  # Show first 10
                start_s = rest.start_time_ms / 1000
                overview.append(f"    {i+1:2d}. {rest.duration_seconds:5.1f}s (at {start_s:6.1f}s)")
            if len(rest_periods) > 10:
                overview.append(f"    ... and {len(rest_periods) - 10} more")
        
        # Rep event timeline (first few events)
        if events:
            overview.append("")
            overview.append(f"🎯 REP EVENT TIMELINE (first 10):")
            for i, event in enumerate(events[:10]):
                time_s = event.timestamp_ms / 1000
                overview.append(f"    {i+1:2d}. {event.event_type.name:11s} at {time_s:6.1f}s (sample {event.sample_number})")
            if len(events) > 10:
                overview.append(f"    ... and {len(events) - 10} more events")
        
        self.overview_text.delete("1.0", tk.END)
        self.overview_text.insert("1.0", "\n".join(overview))
    
    def update_force_chart(self):
        """Update force data chart with rep events overlay"""
        if not self.data:
            return
        
        self.ax_force.clear()
        
        samples = self.data.force_samples
        events = self.data.rep_events
        if not samples:
            return
        
        # Time axis in seconds
        times = [s.timestamp_ms / 1000.0 for s in samples]
        forces = [s.force_kg for s in samples]
        hands = [s.hand for s in samples]
        
        # Separate by hand - only plot non-zero forces
        left_times = [t for t, h, f in zip(times, hands, forces) if h == HandSelection.LEFT and f > 0]
        left_forces = [f for t, h, f in zip(times, hands, forces) if h == HandSelection.LEFT and f > 0]
        right_times = [t for t, h, f in zip(times, hands, forces) if h == HandSelection.RIGHT and f > 0]
        right_forces = [f for t, h, f in zip(times, hands, forces) if h == HandSelection.RIGHT and f > 0]
        
        # Plot force data with proper gaps (no connecting lines through zero)
        if left_times:
            self._plot_with_gaps(left_times, left_forces, 'b-', 'Left Hand')
        if right_times:
            self._plot_with_gaps(right_times, right_forces, 'r-', 'Right Hand')
        
        # Add rep events directly on the force chart
        self._add_rep_events_to_force_chart(samples)
        
        # Add rest periods directly on the force chart
        self._add_rest_periods_to_force_chart()
        
        self.ax_force.set_ylabel('Force (kg)')
        self.ax_force.set_xlabel('Time (seconds)')
        self.ax_force.set_title('OPTIMIZED Endurance Training: Force + Event Lanes + Rest Periods')
        self.ax_force.grid(True, alpha=0.3)
        
        # Create comprehensive legend: force data + rep events + rest periods
        self._create_dual_legend()
        
        self.fig.tight_layout()
        self.canvas.draw()
    
    def _plot_with_gaps(self, times, forces, style, label):
        """Plot force data with proper gaps - no connecting lines through zero periods"""
        if not times or not forces:
            return
            
        sample_interval = 1000.0 / 60.0 / 1000.0  # 60Hz in seconds = ~0.0167s
        gap_threshold = sample_interval * 2  # If gap > 2 samples, break the line
        
        # Group consecutive points (no gaps between them)
        segments = []
        current_segment_times = [times[0]]
        current_segment_forces = [forces[0]]
        
        for i in range(1, len(times)):
            time_gap = times[i] - times[i-1]
            
            if time_gap <= gap_threshold:
                # Continuous - add to current segment
                current_segment_times.append(times[i])
                current_segment_forces.append(forces[i])
            else:
                # Gap detected - save current segment and start new one
                segments.append((current_segment_times[:], current_segment_forces[:]))
                current_segment_times = [times[i]]
                current_segment_forces = [forces[i]]
        
        # Don't forget the last segment
        if current_segment_times:
            segments.append((current_segment_times, current_segment_forces))
        
        # Plot each segment separately (creates natural gaps)
        for i, (seg_times, seg_forces) in enumerate(segments):
            segment_label = label if i == 0 else None  # Only label first segment for legend
            self.ax_force.plot(seg_times, seg_forces, style, label=segment_label, alpha=0.8, linewidth=1)
    
    def _add_rep_events_to_force_chart(self, samples):
        """Add rep events in vertical lanes to prevent overlap"""
        if not self.data or not self.data.rep_events or not samples:
            return
        
        # Event styling with lane assignments - SMALL DOTS ONLY
        event_config = {
            RepEventType.REP_START: {'color': 'green', 'shape': 'o', 'lane': 0, 'name': 'START'},
            RepEventType.REP_SUCCESS: {'color': 'blue', 'shape': 'o', 'lane': 1, 'name': 'SUCCESS'}, 
            RepEventType.REP_FAILED: {'color': 'red', 'shape': 'o', 'lane': 2, 'name': 'FAILED'},
            RepEventType.REP_SKIP: {'color': 'orange', 'shape': 'o', 'lane': 3, 'name': 'SKIP'},
            RepEventType.REP_REST_SKIP: {'color': 'purple', 'shape': 'o', 'lane': 4, 'name': 'REST_SKIP'},
            RepEventType.SET_REST_SKIP: {'color': 'brown', 'shape': 'o', 'lane': 5, 'name': 'SET_REST_SKIP'}
        }
        
        # Get force range for positioning events ACROSS THE ENTIRE Y-AXIS
        all_forces = [s.force_kg for s in samples if s.force_kg > 0]
        if not all_forces:
            return
        
        max_force = max(all_forces)
        min_force = min(all_forces)
        force_range = max_force - min_force
        
        # Expand the chart area to give more room for events
        expanded_min = min_force - force_range * 0.1  # Add 10% padding below
        expanded_max = max_force + force_range * 0.1  # Add 10% padding above
        total_height = expanded_max - expanded_min
        
        # Create event lanes ACROSS THE ENTIRE HEIGHT
        num_lanes = 6
        lane_height = total_height / num_lanes  # Each lane gets equal space
        
        # Create lane background strips across the FULL height
        for i in range(num_lanes):
            lane_y_bottom = expanded_min + i * lane_height
            lane_y_top = lane_y_bottom + lane_height
            lane_y_center = lane_y_bottom + lane_height/2
            
            lane_color = 'lightgray' if i % 2 == 0 else 'whitesmoke'
            
            # Add full-height background strip for this lane
            self.ax_force.axhspan(lane_y_bottom, lane_y_top, 
                                color=lane_color, alpha=0.15, zorder=0)
            
            # Add subtle horizontal grid line at lane center
            self.ax_force.axhline(y=lane_y_center, color='gray', 
                                alpha=0.3, linestyle='--', linewidth=0.5, zorder=1)
        
        # Group events by lane to handle overlaps within the same lane
        events_by_lane = {i: [] for i in range(num_lanes)}
        
        for event in self.data.rep_events:
            time_s = event.timestamp_ms / 1000
            config = event_config.get(event.event_type)
            if config:
                events_by_lane[config['lane']].append((time_s, event, config))
        
        # Plot events in their designated lanes with FULL HEIGHT spacing
        for lane_id, lane_events in events_by_lane.items():
            if not lane_events:
                continue
                
            # Calculate lane center position across the full height
            lane_y_center = expanded_min + (lane_id + 0.5) * lane_height
            
            # Sort events by time for overlap detection
            lane_events.sort(key=lambda x: x[0])
            
            # Handle overlaps within the same lane with more generous spacing
            for i, (time_s, event, config) in enumerate(lane_events):
                y_offset = 0
                
                # Check for time overlaps with previous events in the same lane
                if i > 0:
                    prev_time = lane_events[i-1][0]
                    if abs(time_s - prev_time) < 3.0:  # Events within 3 seconds
                        # Create larger alternating offsets with the generous lane height
                        y_offset = (lane_height * 0.15) * (1 if i % 2 == 0 else -1)
                
                y_position = lane_y_center + y_offset
                
                # Add SMALL colored dot markers - no text
                self.ax_force.scatter([time_s], [y_position], c=config['color'], 
                                    marker=config['shape'], s=30, alpha=0.9, 
                                    edgecolors='white', linewidths=0.8, zorder=10)
                
                # NO text labels - just clean colored dots
        
        # Set the expanded y-axis limits to show all lanes
        self.ax_force.set_ylim(expanded_min, expanded_max)
        
        # Add lane labels on the right side
        self._add_event_lane_labels(expanded_min, lane_height, event_config)
    
    def _add_event_lane_labels(self, expanded_min, lane_height, event_config):
        """Add labels for event lanes on the right side of the chart (FULL HEIGHT)"""
        # Get the current axis limits to position labels outside the plot area
        xlim = self.ax_force.get_xlim()
        label_x = xlim[1] + (xlim[1] - xlim[0]) * 0.02  # Position labels just right of the chart
        
        # Add lane labels with colors and shapes - FULL HEIGHT VERSION
        lane_order = [0, 1, 2, 3, 4, 5]  # Order lanes from bottom to top
        
        for lane_id in lane_order:
            # Find the event type for this lane
            event_type = None
            config = None
            for et, cfg in event_config.items():
                if cfg['lane'] == lane_id:
                    event_type = et
                    config = cfg
                    break
            
            if config:
                # Calculate lane center with the new full-height system
                lane_y = expanded_min + (lane_id + 0.5) * lane_height
                
                # Add small colored circle marker to match chart dots
                self.ax_force.scatter([label_x], [lane_y], c=config['color'], 
                                    marker='o', s=40, alpha=0.9, 
                                    edgecolors='white', linewidths=1, zorder=10)
                
                # Add text label with better styling
                self.ax_force.text(label_x + (xlim[1] - xlim[0]) * 0.015, lane_y, 
                                 config['name'], ha='left', va='center', 
                                 fontsize=10, fontweight='bold', color=config['color'],
                                 bbox=dict(boxstyle="round,pad=0.3", 
                                          facecolor='white', alpha=0.9, 
                                          edgecolor=config['color']))
        
        # Add section title at the top
        section_title_y = expanded_min + (6 * lane_height) + lane_height * 0.2
        self.ax_force.text(label_x, section_title_y, 'REP EVENT LANES', 
                         ha='left', va='center', fontsize=11, 
                         fontweight='bold', color='black', 
                         bbox=dict(boxstyle="round,pad=0.4", facecolor='lightblue', alpha=0.8))
    
    def _add_rest_periods_to_force_chart(self):
        """Add rest periods as shaded regions directly on the force chart"""
        if not self.data or not self.data.rest_periods:
            return
        
        # Get force range for positioning
        all_forces = [s.force_kg for s in self.data.force_samples if s.force_kg > 0]
        if not all_forces:
            return
        
        max_force = max(all_forces)
        
        # Add rest periods as shaded vertical spans
        for rest in self.data.rest_periods:
            start_s = rest.start_time_ms / 1000
            end_s = rest.end_time_ms / 1000
            duration = rest.duration_seconds
            
            # Color based on duration (shorter = red, longer = blue)
            if duration < 5:
                color = 'lightcoral'
                alpha = 0.2
            elif duration < 15:
                color = 'lightblue' 
                alpha = 0.25
            else:
                color = 'lightgreen'
                alpha = 0.3
            
            # Add vertical span for the rest period
            self.ax_force.axvspan(start_s, end_s, color=color, alpha=alpha, zorder=1)
            
            # Add duration label if rest period is long enough and not too crowded
            if duration > 2 and len(self.data.rest_periods) < 20:
                # Position label in middle of rest period, at 10% of max force height
                label_time = start_s + (end_s - start_s) / 2
                label_y = max_force * 0.1
                
                self.ax_force.text(label_time, label_y, f'{duration:.1f}s',
                                 ha='center', va='center', fontsize=8, fontweight='bold',
                                 bbox=dict(boxstyle="round,pad=0.3", facecolor='white', alpha=0.8))
    
    def _create_dual_legend(self):
        """Create a streamlined legend - events now shown in right-side lanes"""
        # Force data legend elements
        force_elements = []
        
        # Get existing force plot legend elements
        handles, labels = self.ax_force.get_legend_handles_labels()
        force_elements.extend(list(zip(handles, labels)))
        
        # Note: Rep events are now shown in dedicated lanes with labels on the right
        # No need to duplicate them in the legend
        
        # Add separator for rest periods
        if self.data and self.data.rest_periods:
            force_elements.append((plt.Line2D([0], [0], color='white', alpha=0), ""))  # Spacer
            
            # Add rest period elements
            rest_colors = [
                ('Rest <5s', 'lightcoral'),
                ('Rest 5-15s', 'lightblue'), 
                ('Rest >15s', 'lightgreen')
            ]
            
            for label, color in rest_colors:
                rest_patch = plt.Rectangle((0, 0), 1, 1, facecolor=color, alpha=0.3, 
                                         edgecolor='black', linewidth=0.5)
                force_elements.append((rest_patch, label))
        
        # Create the combined legend
        if force_elements:
            legend_handles = [elem[0] for elem in force_elements]
            legend_labels = [elem[1] for elem in force_elements]
            
            self.ax_force.legend(handles=legend_handles, labels=legend_labels, 
                               bbox_to_anchor=(0.5, -0.12), loc='upper center', 
                               fontsize=9, framealpha=0.95, title="Force Data & Rest Periods (Rep Events → Right Lanes)",
                               title_fontsize=10, ncol=len(legend_labels))
    
    def _create_rest_overlay(self, times):
        """Create rest period overlay strip"""
        if not self.data or not self.data.rest_periods:
            self.ax_rest.text(0.5, 0.5, 'No Rest Periods', ha='center', va='center', 
                             transform=self.ax_rest.transAxes)
            self.ax_rest.set_xlim(0, max(times) if times else 1)
            self.ax_rest.set_ylim(0, 1)
            self.ax_rest.set_ylabel('Rest')
            self.ax_rest.set_xticks([])
            return
        
        # Plot rest periods as colored blocks
        for i, rest in enumerate(self.data.rest_periods):
            start_s = rest.start_time_ms / 1000
            end_s = rest.end_time_ms / 1000
            duration = rest.duration_seconds
            
            # Color based on duration (shorter = red, longer = blue)
            color = 'lightcoral' if duration < 5 else 'lightblue' if duration < 15 else 'lightgreen'
            
            self.ax_rest.barh(0.5, end_s - start_s, left=start_s, height=0.8, 
                            color=color, alpha=0.7, edgecolor='black')
            
            # Add duration text if rest period is long enough
            if duration > 2:
                self.ax_rest.text(start_s + (end_s - start_s)/2, 0.5, f'{duration:.1f}s',
                                ha='center', va='center', fontsize=8, fontweight='bold')
        
        self.ax_rest.set_xlim(self.ax_force.get_xlim())
        self.ax_rest.set_ylim(0, 1)
        self.ax_rest.set_ylabel('Rest Periods')
        self.ax_rest.set_title('Rest Periods (Red: <5s, Blue: 5-15s, Green: >15s)')
        self.ax_rest.set_xticklabels([])
    
    def update_rep_analysis(self):
        """Update rep events analysis"""
        if not self.data or not self.data.rep_events:
            return
        
        for ax in [self.ax_success_rate, self.ax_rep_timeline, self.ax_rep_distribution, self.ax_rep_intervals]:
            ax.clear()
        
        events = self.data.rep_events
        stats = self.data.session_stats
        
        # Success rate pie chart
        success_counts = [
            stats.get('successful_reps', 0),
            stats.get('failed_reps', 0),
            stats.get('skipped_reps', 0),
            stats.get('rep_rest_skipped', 0),
            stats.get('set_rest_skipped', 0)
        ]
        labels = ['Success', 'Failed', 'Skipped', 'Rep Rest Skip', 'Set Rest Skip']
        colors = ['green', 'red', 'orange', 'purple', 'brown']
        
        # Only plot if there's data
        if sum(success_counts) > 0:
            wedges, texts, autotexts = self.ax_success_rate.pie(success_counts, labels=labels, colors=colors, 
                                                              autopct='%1.1f%%', startangle=90)
            self.ax_success_rate.set_title(f'Rep Outcomes (Total: {stats.get("total_reps", 0)})')
        
        # Rep events timeline
        event_times = [e.timestamp_ms / 1000 for e in events]
        event_types = [e.event_type.value for e in events]
        event_colors_timeline = {
            RepEventType.REP_START.value: 'green',           # 0
            RepEventType.REP_SUCCESS.value: 'blue',          # 1 
            RepEventType.REP_FAILED.value: 'red',            # 2
            RepEventType.REP_SKIP.value: 'orange',           # 3
            RepEventType.REP_REST_SKIP.value: 'purple',      # 4
            RepEventType.SET_REST_SKIP.value: 'brown'        # 5
        }
        colors_timeline = [event_colors_timeline.get(et, 'black') for et in event_types]
        
        if event_times:
            self.ax_rep_timeline.scatter(event_times, event_types, c=colors_timeline, alpha=0.7, s=40)
            self.ax_rep_timeline.set_xlabel('Time (seconds)')
            self.ax_rep_timeline.set_ylabel('Event Type')
            self.ax_rep_timeline.set_title('Rep Events Timeline')
            self.ax_rep_timeline.set_yticks([0, 1, 2, 3, 4, 5])
            self.ax_rep_timeline.set_yticklabels(['START', 'SUCCESS', 'FAILED', 'SKIP', 'REST_SKIP', 'SET_REST_SKIP'])
            self.ax_rep_timeline.grid(True, alpha=0.3)
        
        # Event type distribution
        event_type_counts = {}
        for event in events:
            event_type_counts[event.event_type.name] = event_type_counts.get(event.event_type.name, 0) + 1
        
        if event_type_counts:
            # Dynamic colors based on what event types we actually have
            color_map = {
                'REP_START': 'green',
                'REP_SUCCESS': 'blue', 
                'REP_FAILED': 'red',
                'REP_SKIP': 'orange',
                'REP_REST_SKIP': 'purple',
                'SET_REST_SKIP': 'brown'
            }
            bar_colors = [color_map.get(event_type, 'gray') for event_type in event_type_counts.keys()]
            
            self.ax_rep_distribution.bar(event_type_counts.keys(), event_type_counts.values(), color=bar_colors)
            self.ax_rep_distribution.set_xlabel('Event Type')
            self.ax_rep_distribution.set_ylabel('Count')
            self.ax_rep_distribution.set_title('Event Type Distribution')
            self.ax_rep_distribution.tick_params(axis='x', rotation=45)
        
        # Rep intervals (time between consecutive reps)
        rep_starts = [e for e in events if e.event_type == RepEventType.REP_START]
        if len(rep_starts) > 1:
            intervals = []
            for i in range(1, len(rep_starts)):
                interval = (rep_starts[i].timestamp_ms - rep_starts[i-1].timestamp_ms) / 1000.0
                intervals.append(interval)
            
            if intervals:
                self.ax_rep_intervals.hist(intervals, bins=min(15, len(intervals)), alpha=0.7, 
                                         color='skyblue', edgecolor='black')
                self.ax_rep_intervals.set_xlabel('Interval (seconds)')
                self.ax_rep_intervals.set_ylabel('Frequency')
                self.ax_rep_intervals.set_title('Rep Start Intervals')
                self.ax_rep_intervals.grid(True, alpha=0.3)
        
        self.rep_fig.tight_layout()
        self.rep_canvas.draw()
    
    def update_rest_analysis(self):
        """Update rest periods analysis"""
        if not self.data or not self.data.rest_periods:
            return
        
        self.ax_hist.clear()
        self.ax_timeline.clear()
        
        rest_periods = self.data.rest_periods
        durations = [rp.duration_seconds for rp in rest_periods]
        
        # Histogram of rest durations
        self.ax_hist.hist(durations, bins=min(20, len(durations)), alpha=0.7, color='skyblue', edgecolor='black')
        self.ax_hist.set_xlabel('Rest Duration (seconds)')
        self.ax_hist.set_ylabel('Frequency')
        self.ax_hist.set_title('Rest Duration Distribution')
        self.ax_hist.grid(True, alpha=0.3)
        
        # Rest duration timeline
        rest_times = [rp.start_time_ms / 1000 for rp in rest_periods]
        self.ax_timeline.scatter(rest_times, durations, alpha=0.7, c=durations, cmap='viridis', s=60)
        self.ax_timeline.set_xlabel('Time (seconds)')
        self.ax_timeline.set_ylabel('Rest Duration (seconds)')
        self.ax_timeline.set_title('Rest Duration Over Time')
        self.ax_timeline.grid(True, alpha=0.3)
        
        # Color bar
        cbar = plt.colorbar(self.ax_timeline.collections[0], ax=self.ax_timeline)
        cbar.set_label('Rest Duration (s)')
        
        self.rest_fig.tight_layout()
        self.rest_canvas.draw()
    
    def update_samples(self):
        """Update raw samples and events tabs"""
        if not self.data:
            return
        
        # Update combined timeline
        self.update_combined_timeline()
        
        # Update force samples with grouping
        samples_text = []
        samples_text.append("=== RAW FORCE SAMPLES (GROUPED) ===\n")
        samples_text.append(f"Total samples: {len(self.data.force_samples):,}\n")
        
        if self.data.force_samples:
            i = 0
            while i < len(self.data.force_samples):
                current_sample = self.data.force_samples[i]
                start_index = i
                start_time = current_sample.timestamp_ms / 1000.0
                
                # Find consecutive samples with same force and hand
                while (i < len(self.data.force_samples) and 
                       self.data.force_samples[i].force_kg == current_sample.force_kg and 
                       self.data.force_samples[i].hand == current_sample.hand):
                    i += 1
                
                end_index = i - 1
                end_time = self.data.force_samples[end_index].timestamp_ms / 1000.0
                count = end_index - start_index + 1
                
                if count == 1:
                    # Single sample
                    samples_text.append(f"{start_index+1:4d}. [{start_time:7.2f}s] {current_sample.force_kg:6.1f}kg {current_sample.hand.name:5s}")
                else:
                    # Grouped samples
                    samples_text.append(f"{start_index+1:4d}-{end_index+1:4d} ({count:3d}x): [{start_time:7.2f}s-{end_time:7.2f}s] {current_sample.force_kg:6.1f}kg {current_sample.hand.name:5s}")
        
        self.samples_text.delete("1.0", tk.END)
        self.samples_text.insert("1.0", "\n".join(samples_text))
        
        # Update rep events
        events_text = []
        events_text.append("=== ALL REP EVENTS ===\n")
        events_text.append(f"Total events: {len(self.data.rep_events):,}\n")
        
        for i, event in enumerate(self.data.rep_events):
            time_s = event.timestamp_ms / 1000.0
            events_text.append(f"{i+1:4d}. [{time_s:7.2f}s] {event.event_type.name:11s} (sample {event.sample_number})")
        
        self.events_text.delete("1.0", tk.END)
        self.events_text.insert("1.0", "\n".join(events_text))
    
    def update_combined_timeline(self):
        """Update combined timeline showing both force samples and rep events"""
        if not self.data:
            return
            
        combined_text = []
        combined_text.append("=== COMBINED TIMELINE (FORCE SAMPLES + REP EVENTS) ===\n")
        combined_text.append(f"Total samples: {len(self.data.force_samples):,} | Total events: {len(self.data.rep_events):,}\n")
        
        # Create combined timeline entries
        timeline_entries = []
        
        # Add grouped force samples
        if self.data.force_samples:
            i = 0
            while i < len(self.data.force_samples):
                current_sample = self.data.force_samples[i]
                start_index = i
                start_time = current_sample.timestamp_ms / 1000.0
                
                # Find consecutive samples with same force and hand
                while (i < len(self.data.force_samples) and 
                       self.data.force_samples[i].force_kg == current_sample.force_kg and 
                       self.data.force_samples[i].hand == current_sample.hand):
                    i += 1
                
                end_index = i - 1
                end_time = self.data.force_samples[end_index].timestamp_ms / 1000.0
                count = end_index - start_index + 1
                
                if count == 1:
                    # Single sample
                    entry = {
                        'time': start_time,
                        'type': 'FORCE',
                        'text': f"FORCE: [{start_time:7.2f}s] {current_sample.force_kg:6.1f}kg {current_sample.hand.name:5s} (sample {start_index+1})"
                    }
                else:
                    # Grouped samples
                    entry = {
                        'time': start_time,
                        'type': 'FORCE',
                        'text': f"FORCE: [{start_time:7.2f}s-{end_time:7.2f}s] {current_sample.force_kg:6.1f}kg {current_sample.hand.name:5s} ({count}x samples {start_index+1}-{end_index+1})"
                    }
                timeline_entries.append(entry)
        
        # Add rep events
        for event in self.data.rep_events:
            time_s = event.timestamp_ms / 1000.0
            entry = {
                'time': time_s,
                'type': 'EVENT',
                'text': f"EVENT: [{time_s:7.2f}s] {event.event_type.name:11s} (sample {event.sample_number})"
            }
            timeline_entries.append(entry)
        
        # Sort by time
        timeline_entries.sort(key=lambda x: x['time'])
        
        # Format output
        for i, entry in enumerate(timeline_entries):
            prefix = "🎯" if entry['type'] == 'EVENT' else "⚖️"
            combined_text.append(f"{i+1:4d}. {prefix} {entry['text']}")
        
        self.combined_text.delete("1.0", tk.END)
        self.combined_text.insert("1.0", "\n".join(combined_text))
    
    def clear_input(self):
        """Clear input field"""
        self.blob_entry.delete("1.0", tk.END)
    
    def run(self):
        """Start the application"""
        self.root.mainloop()


if __name__ == "__main__":
    print("🚀 Starting Endurance Training Temporal Data Visualizer")
    app = EnduranceVisualizerApp()
    app.run()