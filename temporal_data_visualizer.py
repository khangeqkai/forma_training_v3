#!/usr/bin/env python3
"""
Forma Training Temporal Data Blob Visualizer
Decompresses and visualizes endurance/max_pull training temporal data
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

if missing_modules:
    print("❌ Missing required modules:")
    for module in missing_modules:
        print(f"   - {module}")
    print("\n🔧 To install missing modules, run:")
    print("   pip install matplotlib numpy")
    print("   OR run: install_requirements.bat")
    input("\nPress Enter to exit...")
    sys.exit(1)

import base64
import gzip
import struct
from datetime import datetime, timedelta
import json
from typing import List, Tuple, Dict, Optional
from dataclasses import dataclass
from enum import Enum


class HandSelection(Enum):
    LEFT = 0
    RIGHT = 1


class TrainingEventType(Enum):
    # Event type mapping from Flutter TrainingEventRegistry
    # Removed: SET_START = 1 (redundant with rep tracking)
    REP_START = 2
    REP_COMPLETE = 3
    PULL_START = 4
    # Removed: SET_COMPLETE = 5 (redundant with rep tracking)
    REST_START = 6
    REST_END = 7
    HAND_SWITCH = 8
    REP_FAILED = 9
    PULL_COMPLETE = 10
    PULL_FAILED = 11
    SKIP_REST = 12  # User skipped rest period (between reps or sets)
    SESSION_PAUSE = 100
    SESSION_RESUME = 101
    REST_DURATION = 102


@dataclass
class TrainingEvent:
    event_type: TrainingEventType
    timestamp: datetime
    sample_index: int
    payload: Optional[int] = None
    
    def __str__(self):
        payload_str = ""
        if self.payload is not None:
            if self.event_type == TrainingEventType.REP_FAILED and self.payload is not None:
                failure_types = {
                    1: "GRACE_PERIOD_EXPIRED", 
                    2: "ABANDONED_HOLD", 
                    3: "ABANDONED_REST_REP", 
                    4: "ABANDONED_REST_SET", 
                    5: "ABANDONED_GENERAL"
                }
                failure_type = failure_types.get(self.payload, f"UNKNOWN({self.payload})")
                payload_str = f" | {failure_type}"
            elif self.event_type == TrainingEventType.HAND_SWITCH:
                hands = {0: "LEFT", 1: "RIGHT", 2: "NONE"}
                hand = hands.get(self.payload, f"UNKNOWN({self.payload})")
                payload_str = f" | {hand}"
            elif self.event_type == TrainingEventType.REST_DURATION:
                payload_str = f" | {self.payload}s"
            elif self.event_type == TrainingEventType.SKIP_REST:
                rest_types = {1: "REST_BETWEEN_REPS", 2: "REST_BETWEEN_SETS"}
                rest_type = rest_types.get(self.payload, f"UNKNOWN({self.payload})")
                payload_str = f" | {rest_type}"
            else:
                payload_str = f" | {self.payload}"
        return f"[{self.timestamp.strftime('%H:%M:%S.%f')[:-3]}] {self.event_type.name}{payload_str}"


@dataclass
class BinaryStreamHeader:
    sample_count: int
    event_data_length: int


@dataclass
class DecompressedData:
    force_data: List[Tuple[float, HandSelection]]
    events: List[TrainingEvent]
    sample_rate_hz: int = 60


class TemporalDataDecompressor:
    """Decompresses Forma training temporal data blobs"""
    
    @staticmethod
    def decompress_blob(blob_data: str, session_start_time: Optional[datetime] = None) -> Optional[DecompressedData]:
        """
        Decompress base64-encoded temporal data blob
        Args:
            blob_data: Base64-encoded compressed binary data
            session_start_time: When the training session started (defaults to now)
        """
        try:
            # Parse blob data - handle different input formats
            blob_data = blob_data.strip().replace('\n', '').replace(' ', '')
            
            # Debug output
            print(f"🔍 Blob data length: {len(blob_data)}")
            print(f"🔍 First 50 chars: {blob_data[:50]}")
            print(f"🔍 Last 50 chars: {blob_data[-50:]}")
            
            # If it starts with quotes, remove them
            if blob_data.startswith('"') and blob_data.endswith('"'):
                blob_data = blob_data[1:-1]
                print(f"🔍 Removed quotes, new length: {len(blob_data)}")
            
            # First try to decode hex to see if it contains base64 data
            if blob_data.startswith('\\x') or all(c in '0123456789abcdefABCDEF' for c in blob_data):
                print("🔍 Detected HEX-encoded data, checking if it contains base64...")
                try:
                    # Remove \x prefix if present
                    if blob_data.startswith('\\x'):
                        hex_string = blob_data[2:]
                    else:
                        hex_string = blob_data
                    
                    # Convert hex to binary, then to string to check for base64
                    hex_binary = bytes.fromhex(hex_string)
                    potential_base64 = hex_binary.decode('utf-8', errors='ignore')
                    print(f"🔍 Hex decoded to: {potential_base64[:50]}")
                    
                    # Check if the result looks like base64 (starts with common base64 chars)
                    if potential_base64.startswith(('H4sI', 'UEsD', 'iVBOR')) or potential_base64.replace('+', '').replace('/', '').replace('=', '').isalnum():
                        print("🔍 Hex-decoded data appears to be base64, attempting base64 decode...")
                        # Fix base64 padding if needed
                        missing_padding = len(potential_base64) % 4
                        if missing_padding:
                            potential_base64 += '=' * (4 - missing_padding)
                        compressed_binary = base64.b64decode(potential_base64)
                        print(f"✅ HEX→BASE64 decode successful: {len(compressed_binary)} bytes")
                    else:
                        # Use raw hex binary
                        compressed_binary = hex_binary
                        print(f"✅ HEX decode successful: {len(compressed_binary)} bytes")
                        
                except Exception as e:
                    print(f"❌ HEX decode error: {e}")
                    return None
            else:
                print("🔍 Detected BASE64-encoded data")
                # Base64 decode with padding fix
                try:
                    # Fix base64 padding if needed
                    missing_padding = len(blob_data) % 4
                    if missing_padding:
                        blob_data += '=' * (4 - missing_padding)
                    
                    compressed_binary = base64.b64decode(blob_data)
                    print(f"✅ Base64 decode successful: {len(compressed_binary)} bytes")
                except Exception as e:
                    print(f"❌ Base64 decode error: {e}")
                    return None
            
            # Check if data is GZIP compressed
            print(f"🔍 Binary data first 10 bytes: {compressed_binary[:10]}")
            print(f"🔍 Binary data as hex: {compressed_binary[:10].hex()}")
            print(f"🔍 Binary data as text (if readable): {compressed_binary[:50]}")
            
            # Check GZIP magic bytes (1f 8b)
            if len(compressed_binary) >= 2 and compressed_binary[0] == 0x1f and compressed_binary[1] == 0x8b:
                print("🔍 GZIP compression detected")
                try:
                    binary_stream = gzip.decompress(compressed_binary)
                    print(f"✅ GZIP decompress successful: {len(binary_stream)} bytes")
                except Exception as e:
                    print(f"❌ GZIP decompress error: {e}")
                    return None
            else:
                print("🔍 No GZIP compression detected, using raw binary data")
                binary_stream = compressed_binary
            
            # Parse binary stream
            header = TemporalDataDecompressor._parse_header(binary_stream)
            if not header:
                print("Failed to parse binary stream header")
                return None
            
            print(f"📊 Header: {header.sample_count} samples, {header.event_data_length} bytes of event data")
            
            # Split streams
            streams = TemporalDataDecompressor._split_streams(binary_stream, header)
            if not streams:
                print("Failed to split binary streams")
                return None
            
            # Decompress force data
            force_data = TemporalDataDecompressor._decompress_force_stream(streams['force'])
            if not force_data:
                print("Failed to decompress force stream")
                return None
                
            # Decompress events
            print(f"🔍 Event stream size: {len(streams['events'])} bytes")
            events = TemporalDataDecompressor._decompress_event_stream(
                streams['events'], 
                session_start_time or datetime.now(),
                len(force_data)
            )
            print(f"🔍 Events found: {len(events)}")
            
            print(f"✅ Decompressed: {len(force_data)} force samples, {len(events)} events")
            
            # Apply hand switching events to force data
            corrected_force_data = TemporalDataDecompressor._apply_hand_switching(force_data, events)
            
            return DecompressedData(
                force_data=corrected_force_data,
                events=events
            )
            
        except Exception as e:
            print(f"❌ Decompression error: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _parse_header(binary_stream: bytes) -> Optional[BinaryStreamHeader]:
        """Parse binary stream header (8 bytes: sample_count + event_data_length)"""
        try:
            if len(binary_stream) < 8:  # 2 uint32 values
                return None
            
            # Unpack header: sample_count, event_data_length (little-endian)
            header_data = struct.unpack('<2I', binary_stream[:8])
            
            return BinaryStreamHeader(
                sample_count=header_data[0],
                event_data_length=header_data[1]
            )
        except:
            return None
    
    @staticmethod
    def _split_streams(binary_stream: bytes, header: BinaryStreamHeader) -> Optional[Dict]:
        """Split binary stream into event and force streams (Flutter structure)"""
        try:
            # Skip header (8 bytes)
            offset = 8
            
            # Event stream (comes first in Flutter structure)
            event_end = offset + header.event_data_length
            event_stream = binary_stream[offset:event_end]
            
            # Force stream (remainder after events)
            force_stream = binary_stream[event_end:]
            
            return {
                'force': force_stream,
                'events': event_stream
            }
        except:
            return None
    
    @staticmethod
    def _decompress_force_stream(force_stream: bytes) -> Optional[List[Tuple[float, HandSelection]]]:
        """Decompress force stream (baseline + zigzag encoded deltas, no hand data)"""
        try:
            if len(force_stream) == 0:
                return []
                
            force_data = []
            offset = 0
            
            # Read baseline force (first absolute value)
            baseline_encoded, bytes_read = TemporalDataDecompressor._read_varint(force_stream, offset)
            if bytes_read == 0:
                return []
            offset += bytes_read
            
            current_force = TemporalDataDecompressor._zigzag_decode(baseline_encoded) / 10.0
            current_force = round(current_force, 1)  # Maintain precision
            
            # All samples start as LEFT hand (hand switching is handled by events)
            current_hand = HandSelection.LEFT
            force_data.append((current_force, current_hand))
            
            # Read deltas and reconstruct absolute values
            while offset < len(force_stream):
                delta_encoded, bytes_read = TemporalDataDecompressor._read_varint(force_stream, offset)
                if bytes_read == 0:
                    break
                offset += bytes_read
                
                delta = TemporalDataDecompressor._zigzag_decode(delta_encoded) / 10.0
                current_force += delta
                current_force = round(current_force, 1)  # Maintain precision
                
                # Hand selection is determined by events, not force stream
                # For now, assume alternating hands (this will be corrected by hand switch events)
                force_data.append((current_force, current_hand))
            
            print(f"🔍 Force stream: {len(force_data)} samples, range: {min(f[0] for f in force_data):.1f} to {max(f[0] for f in force_data):.1f} kg")
            return force_data
            
        except Exception as e:
            print(f"❌ Force stream decompression error: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _decompress_event_stream(event_stream: bytes, session_start: datetime, sample_count: int) -> List[TrainingEvent]:
        """Decompress event stream"""
        events = []
        offset = 0
        
        print(f"🔍 Event stream debug: {len(event_stream)} bytes")
        if len(event_stream) > 0:
            print(f"🔍 First 20 bytes of event stream: {event_stream[:20].hex()}")
            
            # Let's analyze the hex pattern manually first
            hex_data = event_stream[:20].hex()
            print(f"🔍 Analyzing hex pattern: {hex_data}")
            
            # Manual decode to understand the pattern
            print(f"🔍 Manual varint analysis:")
            temp_offset = 0
            for i in range(10):  # Max 10 values to avoid infinite loop
                if temp_offset >= len(event_stream):
                    break
                value, bytes_consumed = TemporalDataDecompressor._read_varint(event_stream, temp_offset)
                hex_bytes = event_stream[temp_offset:temp_offset + bytes_consumed].hex()
                print(f"🔍   Offset {temp_offset:2d}: varint {value:4d} (0x{hex_bytes})")
                temp_offset += bytes_consumed
            
            # Let's break this down byte by byte
            for i in range(min(20, len(event_stream))):
                print(f"🔍 Byte {i:2d}: 0x{event_stream[i]:02x} ({event_stream[i]:3d})")
        
        # Based on manual analysis, let's parse the exact pattern:
        # 0, 8, 1, 27, 1, 27, 2, 376, 3, 376, 5, 376, 8, 0, 169, 4, 102
        # This should be: (0,8), (27,1), (376,2), (376,3), (376,5), (0,8), (169,4), (102,?)
        
        try:
            event_count = 0
            # Let's use the manual varint results to parse correctly
            varint_values = []
            temp_offset = 0
            while temp_offset < len(event_stream):
                value, bytes_consumed = TemporalDataDecompressor._read_varint(event_stream, temp_offset)
                varint_values.append(value)
                temp_offset += bytes_consumed
            
            print(f"🔍 All varint values: {varint_values}")
            
            # Parse correctly: sample_index, event_id, [payload if required]
            i = 0
            while i < len(varint_values):
                if i + 1 >= len(varint_values):
                    break
                    
                sample_index = varint_values[i]
                event_id = varint_values[i + 1]
                i += 2
                
                print(f"\n🔍 Processing event {event_count + 1}: sample_index={sample_index}, event_id={event_id}")
                
                # Check for payload based on Flutter TrainingEventRegistry
                payload = None
                events_with_payload = {8, 9, 102}  # HAND_SWITCH=8, REP_FAILED=9, REST_DURATION=102
                
                # Debug event ID recognition for REP_FAILED with failure reasons
                if event_id == 9:
                    failure_reason_preview = "UNKNOWN"
                    if i < len(varint_values):
                        failure_reasons = {
                            1: "GRACE_PERIOD_EXPIRED", 
                            2: "ABANDONED_HOLD", 
                            3: "ABANDONED_REST_REP", 
                            4: "ABANDONED_REST_SET", 
                            5: "ABANDONED_GENERAL"
                        }
                        failure_reason_preview = failure_reasons.get(varint_values[i], f"UNKNOWN({varint_values[i]})")
                    print(f"🔍 FOUND REP_FAILED EVENT (ID: 9) at sample {sample_index}, reason: {failure_reason_preview}!")
                
                if event_id in events_with_payload:
                    if i < len(varint_values):
                        payload = varint_values[i]
                        i += 1
                        print(f"🔍 Event {event_id} has payload: {payload}")
                    else:
                        print(f"⚠️ Event {event_id} needs payload but none available")
                else:
                    print(f"🔍 No payload for event type {event_id}")
                
                # Convert to event type
                try:
                    event_type = TrainingEventType(event_id)
                    print(f"🔍 Event type: {event_type.name}")
                except ValueError as e:
                    print(f"❌ Unknown event type: {event_id} - {e}")
                    print(f"❌ Available event types: {[e.value for e in TrainingEventType]}")
                    continue
                except Exception as e:
                    print(f"❌ Error converting event type {event_id}: {e}")
                    continue
                
                # Calculate timestamp (assuming 60Hz sampling)
                timestamp = session_start + timedelta(seconds=sample_index / 60.0)
                
                events.append(TrainingEvent(
                    event_type=event_type,
                    timestamp=timestamp,
                    sample_index=sample_index,
                    payload=payload
                ))
                
                event_count += 1
                print(f"✅ Successfully parsed event {event_count}")
                
                # Safety break to avoid infinite loops
                if event_count > 100:
                    print("⚠️ Too many events, breaking to avoid infinite loop")
                    break
            
        except Exception as e:
            print(f"❌ Event stream decompression error: {e}")
            import traceback
            traceback.print_exc()
        
        print(f"🔍 Total events parsed: {len(events)}")
        return events
    
    @staticmethod
    def _apply_hand_switching(force_data: List[Tuple[float, HandSelection]], events: List[TrainingEvent]) -> List[Tuple[float, HandSelection]]:
        """Apply hand switching events to correct hand assignment in force data"""
        if not force_data or not events:
            return force_data
        
        # Find all hand switch events sorted by sample index
        hand_switches = [e for e in events if e.event_type == TrainingEventType.HAND_SWITCH]
        hand_switches.sort(key=lambda e: e.sample_index)
        
        print(f"🔍 Applying {len(hand_switches)} hand switch events to force data")
        
        # Create corrected force data
        corrected_data = []
        current_hand = HandSelection.LEFT  # Start with left hand
        switch_index = 0
        
        for i, (force, _) in enumerate(force_data):
            # Check if we need to switch hands at this sample
            while (switch_index < len(hand_switches) and 
                   hand_switches[switch_index].sample_index <= i):
                # Switch hands
                current_hand = HandSelection.RIGHT if current_hand == HandSelection.LEFT else HandSelection.LEFT
                print(f"🔄 Hand switch at sample {i}: now {current_hand.name}")
                switch_index += 1
            
            corrected_data.append((force, current_hand))
        
        # Show hand distribution
        left_count = sum(1 for _, h in corrected_data if h == HandSelection.LEFT)
        right_count = len(corrected_data) - left_count
        print(f"🔍 Hand distribution after correction: {left_count} left ({100*left_count/len(corrected_data):.1f}%), {right_count} right ({100*right_count/len(corrected_data):.1f}%)")
        
        return corrected_data
    
    @staticmethod
    def _read_varint(data: bytes, offset: int) -> Tuple[int, int]:
        """Read varint-encoded integer"""
        if offset >= len(data):
            return 0, 0
            
        result = 0
        shift = 0
        bytes_read = 0
        
        while offset + bytes_read < len(data):
            byte = data[offset + bytes_read]
            bytes_read += 1
            
            result |= (byte & 0x7F) << shift
            
            # If MSB is 0, this is the last byte
            if (byte & 0x80) == 0:
                break
                
            shift += 7
            
            if shift >= 64:  # Prevent infinite loops
                print(f"⚠️ Varint too long at offset {offset}")
                break
        
        return result, bytes_read
    
    @staticmethod
    def _zigzag_decode(n: int) -> int:
        """Decode zigzag-encoded integer"""
        return (n >> 1) ^ (-(n & 1))


class TemporalDataVisualizerApp:
    """Main GUI application for visualizing temporal data"""
    
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("Forma Training Temporal Data Visualizer")
        self.root.geometry("1400x900")
        
        self.data: Optional[DecompressedData] = None
        self.setup_ui()
    
    def setup_ui(self):
        """Setup the user interface"""
        # Main frame
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Input section
        input_frame = ttk.LabelFrame(main_frame, text="Temporal Data Blob Input", padding=10)
        input_frame.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Label(input_frame, text="Paste temporal data blob (base64):").pack(anchor=tk.W)
        
        self.blob_entry = scrolledtext.ScrolledText(input_frame, height=4, width=80)
        self.blob_entry.pack(fill=tk.X, pady=5)
        
        button_frame = ttk.Frame(input_frame)
        button_frame.pack(fill=tk.X)
        
        ttk.Button(button_frame, text="Analyze Blob", command=self.analyze_blob).pack(side=tk.LEFT)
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
        self.setup_events_tab()
        self.setup_timeline_tab()
    
    def setup_overview_tab(self):
        """Setup overview tab"""
        self.overview_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.overview_frame, text="Overview")
        
        self.overview_text = scrolledtext.ScrolledText(self.overview_frame, height=20)
        self.overview_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
    
    def setup_force_chart_tab(self):
        """Setup force data chart tab"""
        self.chart_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.chart_frame, text="Force Chart")
        
        # Matplotlib figure with 2 subplots: events, force
        self.fig, (self.ax_events, self.ax1) = plt.subplots(2, 1, figsize=(12, 8), 
                                                             gridspec_kw={'height_ratios': [1, 3]})
        self.canvas = FigureCanvasTkAgg(self.fig, self.chart_frame)
        self.canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def setup_events_tab(self):
        """Setup events tab"""
        self.events_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.events_frame, text="Events")
        
        self.events_text = scrolledtext.ScrolledText(self.events_frame, height=20, font=("Courier", 10))
        self.events_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
    
    def setup_timeline_tab(self):
        """Setup timeline visualization tab"""
        self.timeline_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.timeline_frame, text="Timeline")
        
        # Timeline chart
        self.timeline_fig, self.timeline_ax = plt.subplots(1, 1, figsize=(12, 6))
        self.timeline_canvas = FigureCanvasTkAgg(self.timeline_fig, self.timeline_frame)
        self.timeline_canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def analyze_blob(self):
        """Analyze the input blob data"""
        blob_data = self.blob_entry.get("1.0", tk.END).strip()
        
        if not blob_data:
            messagebox.showerror("Error", "Please paste temporal data blob")
            return
        
        try:
            # Try to decompress
            self.data = TemporalDataDecompressor.decompress_blob(blob_data)
            
            if not self.data:
                messagebox.showerror("Error", "Failed to decompress blob data")
                return
            
            # Update all tabs
            self.update_overview()
            self.update_force_chart()
            self.update_events()
            self.update_timeline()
            
            messagebox.showinfo("Success", f"Successfully analyzed blob!\n"
                              f"Force samples: {len(self.data.force_data)}\n"
                              f"Events: {len(self.data.events)}")
            
        except Exception as e:
            messagebox.showerror("Error", f"Analysis failed: {str(e)}")
    
    def update_overview(self):
        """Update overview tab"""
        if not self.data:
            return
        
        overview = []
        overview.append("=== TEMPORAL DATA ANALYSIS ===\n")
        
        # Basic stats
        force_data = self.data.force_data
        events = self.data.events
        
        overview.append(f"📊 FORCE DATA:")
        overview.append(f"  • Samples: {len(force_data):,}")
        overview.append(f"  • Duration: ~{len(force_data) / 60:.1f} seconds")
        overview.append(f"  • Sample rate: {self.data.sample_rate_hz} Hz")
        
        if force_data:
            forces = [f[0] for f in force_data]
            overview.append(f"  • Force range: {min(forces):.1f} - {max(forces):.1f} kg")
            overview.append(f"  • Average force: {sum(forces) / len(forces):.1f} kg")
        
        # Hand distribution
        left_count = sum(1 for f in force_data if f[1] == HandSelection.LEFT)
        right_count = len(force_data) - left_count
        overview.append(f"  • Left hand: {left_count:,} samples ({100*left_count/len(force_data):.1f}%)")
        overview.append(f"  • Right hand: {right_count:,} samples ({100*right_count/len(force_data):.1f}%)")
        
        overview.append(f"\n🎯 EVENTS:")
        overview.append(f"  • Total events: {len(events)}")
        
        # Event type breakdown with detailed abandon types
        event_counts = {}
        abandon_breakdown = {}
        for event in events:
            event_type = event.event_type.name
            event_counts[event_type] = event_counts.get(event_type, 0) + 1
            
            # Track failure types separately (REP_FAILED with failure reason payloads)
            if event.event_type == TrainingEventType.REP_FAILED and event.payload is not None:
                failure_types = {
                    1: "Grace Period Expired", 
                    2: "Abandoned During Hold", 
                    3: "Abandoned During Rest-Rep", 
                    4: "Abandoned During Rest-Set", 
                    5: "General Abandonment"
                }
                failure_type = failure_types.get(event.payload, f"Unknown({event.payload})")
                abandon_breakdown[failure_type] = abandon_breakdown.get(failure_type, 0) + 1
        
        for event_type, count in sorted(event_counts.items()):
            if event_type == "REP_FAILED" and abandon_breakdown:
                overview.append(f"  • {event_type} (All Failure Types): {count}")
                for failure_type, failure_count in sorted(abandon_breakdown.items()):
                    overview.append(f"      - {failure_type}: {failure_count}")
            elif event_type == "REP_FAILED":
                overview.append(f"  • {event_type} (Grace Period Expired): {count}")
            else:
                overview.append(f"  • {event_type}: {count}")
        
        # Timeline
        if events:
            first_event = min(events, key=lambda e: e.timestamp)
            last_event = max(events, key=lambda e: e.timestamp)
            duration = last_event.timestamp - first_event.timestamp
            overview.append(f"\n⏱️ TIMELINE:")
            overview.append(f"  • First event: {first_event.timestamp.strftime('%H:%M:%S.%f')[:-3]} ({first_event.event_type.name})")
            overview.append(f"  • Last event: {last_event.timestamp.strftime('%H:%M:%S.%f')[:-3]} ({last_event.event_type.name})")
            overview.append(f"  • Event span: {duration.total_seconds():.1f} seconds")
        
        self.overview_text.delete("1.0", tk.END)
        self.overview_text.insert("1.0", "\n".join(overview))
    
    def update_force_chart(self):
        """Update force data chart"""
        if not self.data:
            return
        
        self.ax_events.clear()
        self.ax1.clear()
        
        force_data = self.data.force_data
        
        if not force_data:
            return
        
        # Time axis (assuming 60Hz)
        times = [i / 60.0 for i in range(len(force_data))]
        forces = [f[0] for f in force_data]
        hands = [f[1] for f in force_data]
        
        # Force over time
        left_times = [t for t, h in zip(times, hands) if h == HandSelection.LEFT]
        left_forces = [f for f, h in zip(forces, hands) if h == HandSelection.LEFT]
        right_times = [t for t, h in zip(times, hands) if h == HandSelection.RIGHT]
        right_forces = [f for f, h in zip(forces, hands) if h == HandSelection.RIGHT]
        
        self.ax1.plot(left_times, left_forces, 'b-', label='Left Hand', alpha=0.7, linewidth=1)
        self.ax1.plot(right_times, right_forces, 'r-', label='Right Hand', alpha=0.7, linewidth=1)
        self.ax1.set_ylabel('Force (kg)')
        self.ax1.set_xlabel('Time (seconds)')
        self.ax1.set_title('Force Data Over Time')
        self.ax1.grid(True, alpha=0.3)
        
        # Create event overlay strip at the top
        self._create_event_overlay(times)
        
        # Add legends after all plots are complete
        self.ax1.legend(bbox_to_anchor=(1.05, 1), loc='upper left')
        
        self.fig.tight_layout()
        self.canvas.draw()
    
    def update_events(self):
        """Update events tab"""
        if not self.data:
            return
        
        events_text = []
        events_text.append("=== TRAINING EVENTS ===\n")
        
        for i, event in enumerate(sorted(self.data.events, key=lambda e: e.sample_index)):
            sample_time = event.sample_index / 60.0
            
            # Get detailed event name with payload info
            event_name = self._get_event_label(event)
            events_text.append(f"{i+1:3d}. [{sample_time:7.2f}s] {event_name:20s} | Sample: {event.sample_index:5d}")
            
            # Add extra details for specific events
            if event.event_type == TrainingEventType.REP_FAILED and event.payload is not None:
                failure_desc = {
                    1: "Grace period expired (left zone, couldn't return in time)",
                    2: "User abandoned during hold phase (voluntary failure)",
                    3: "User abandoned rest between reps",
                    4: "User abandoned rest between sets",
                    5: "General abandonment"
                }
                events_text.append(f"     Details: {failure_desc.get(event.payload, 'Unknown failure type')}")
            elif event.event_type == TrainingEventType.REP_FAILED:
                events_text.append(f"     Details: Grace period expired (couldn't return to target zone)")
            
            events_text.append("")
        
        self.events_text.delete("1.0", tk.END)
        self.events_text.insert("1.0", "\n".join(events_text))
    
    def update_timeline(self):
        """Update timeline visualization"""
        if not self.data:
            return
        
        self.timeline_ax.clear()
        
        # Create timeline visualization
        events = sorted(self.data.events, key=lambda e: e.sample_index)
        
        if not events:
            return
        
        # Group events by type
        event_types = list(set(e.event_type for e in events))
        
        for i, event_type in enumerate(event_types):
            type_events = [e for e in events if e.event_type == event_type]
            times = [e.sample_index / 60.0 for e in type_events]
            y_positions = [i] * len(times)
            
            color = self._get_event_color(event_type)
            self.timeline_ax.scatter(times, y_positions, c=color, s=50, alpha=0.8, label=event_type.name)
        
        self.timeline_ax.set_xlabel('Time (seconds)')
        self.timeline_ax.set_ylabel('Event Type')
        self.timeline_ax.set_yticks(range(len(event_types)))
        self.timeline_ax.set_yticklabels([et.name for et in event_types])
        self.timeline_ax.set_title('Event Timeline')
        self.timeline_ax.grid(True, alpha=0.3)
        self.timeline_ax.legend(bbox_to_anchor=(1.05, 1), loc='upper left')
        
        self.timeline_fig.tight_layout()
        self.timeline_canvas.draw()
    
    def _create_event_overlay(self, times):
        """Create event overlay strip showing all events as colored markers"""
        if not self.data or not self.data.events:
            self.ax_events.text(0.5, 0.5, 'No Events', ha='center', va='center', transform=self.ax_events.transAxes)
            self.ax_events.set_xlim(0, max(times) if times else 1)
            self.ax_events.set_ylim(0, 1)
            self.ax_events.set_ylabel('Events')
            self.ax_events.set_xticks([])
            self.ax_events.grid(True, alpha=0.3, axis='x')
            return
        
        # Group events by type for vertical stacking
        event_types = {}
        for event in self.data.events:
            event_type = event.event_type
            if event_type not in event_types:
                event_types[event_type] = []
            event_types[event_type].append(event)
        
        # Sort event types for consistent ordering
        sorted_types = sorted(event_types.keys(), key=lambda x: x.value)
        
        # Create y positions for each event type
        y_positions = {}
        y_step = 1.0 / (len(sorted_types) + 1)
        for i, event_type in enumerate(sorted_types):
            y_positions[event_type] = (i + 1) * y_step
        
        # Plot events
        for event_type, events in event_types.items():
            y_pos = y_positions[event_type]
            event_times = [e.sample_index / 60.0 for e in events]
            color = self._get_event_color(event_type)
            
            # Plot as scatter points with different markers for different event types
            marker = self._get_event_marker(event_type)
            
            # For REST events, make them more prominent with text labels
            if event_type in [TrainingEventType.REST_START, TrainingEventType.REST_END, TrainingEventType.REST_DURATION]:
                for event in events:
                    event_time = event.sample_index / 60.0
                    
                    # Use larger markers for REST events
                    self.ax_events.scatter(event_time, y_pos, c=color, s=300, marker=marker, 
                                         alpha=0.9, edgecolors='black', linewidth=2)
                    
                    # Add text labels for clarity
                    if event_type == TrainingEventType.REST_START:
                        label_text = 'REST\nSTART'
                    elif event_type == TrainingEventType.REST_END:
                        label_text = 'REST\nEND'
                    else:  # REST_DURATION
                        label_text = f'REST\n{event.payload}s' if event.payload else 'REST'
                    
                    self.ax_events.text(event_time, y_pos, label_text, 
                                      ha='center', va='center', fontsize=8, fontweight='bold',
                                      color='white' if event_type != TrainingEventType.REST_END else 'black')
            # For REP_FAILED events with abandonment payloads, use diamonds with failure reason text
            elif event_type == TrainingEventType.REP_FAILED and any(e.payload in [2, 3, 4, 5] for e in events):
                for event in events:
                    event_time = event.sample_index / 60.0
                    
                    # Use different colors for different skip types for better visibility
                    skip_colors = {1: 'darkred', 2: 'orange', 3: 'goldenrod', 4: 'brown'}
                    skip_color = skip_colors.get(event.payload, 'gray')
                    
                    # Use diamond marker for all skips (consistent shape)
                    self.ax_events.scatter(event_time, y_pos, c=skip_color, s=250, marker='D', 
                                         alpha=0.9, edgecolors='black', linewidth=2)
                    
                    # Add skip type text instead of just number
                    skip_labels = {1: 'S1', 2: 'S2', 3: 'S3', 4: 'S4'}
                    skip_label = skip_labels.get(event.payload, 'S?')
                    self.ax_events.text(event_time, y_pos, skip_label, 
                                      ha='center', va='center', fontsize=9, fontweight='bold',
                                      color='white')
            # For REP_FAILED events, use X marker with 'GRACE' text (grace period expired)
            elif event_type == TrainingEventType.REP_FAILED:
                for event in events:
                    event_time = event.sample_index / 60.0
                    
                    # Use X marker for grace period failures
                    self.ax_events.scatter(event_time, y_pos, c='red', s=250, marker='X', 
                                         alpha=0.9, edgecolors='darkred', linewidth=2)
                    
                    # Add "GRACE" text (grace period expired is the only REP_FAILED reason)
                    self.ax_events.text(event_time, y_pos, 'GRACE', 
                                      ha='center', va='center', fontsize=7, fontweight='bold',
                                      color='white')
            else:
                # Regular events
                self.ax_events.scatter(event_times, [y_pos] * len(event_times), 
                                     c=color, s=80, marker=marker, alpha=0.8, 
                                     edgecolors='black', linewidth=1, label=event_type.name)
        
        # Configure event overlay axes
        self.ax_events.set_xlim(self.ax1.get_xlim())  # Match x-axis with force chart
        self.ax_events.set_ylim(0, 1)
        self.ax_events.set_ylabel('Events', fontsize=9)
        
        # Add title with corrected semantics
        title_text = 'Event Timeline - Diamonds: S1=Abandoned Hold, S2=Abandoned Rest-Rep, S3=Abandoned Rest-Set, S4=General Abandon | X=Grace Period Expired'
        self.ax_events.set_title(title_text, fontsize=9, pad=10)
        
        # Set y-ticks to show event types
        self.ax_events.set_yticks([y_positions[et] for et in sorted_types])
        self.ax_events.set_yticklabels([et.name for et in sorted_types], fontsize=8)
        
        # Hide x-axis labels (shared with force chart below)
        self.ax_events.set_xticklabels([])
        self.ax_events.grid(True, alpha=0.3, axis='x')
        
        # Add vertical lines to connect events with force data
        for event in self.data.events:
            event_time = event.sample_index / 60.0
            # Subtle vertical line through all charts
            for ax in [self.ax_events, self.ax1]:
                ax.axvline(event_time, color='gray', alpha=0.1, linestyle='-', linewidth=0.5)
    
    def _get_event_marker(self, event_type: TrainingEventType) -> str:
        """Get marker style for event type"""
        markers = {
            # Removed: SET_START and SET_COMPLETE (redundant with rep tracking)
            TrainingEventType.REP_START: 'o',  # circle
            TrainingEventType.REP_COMPLETE: '^',  # triangle up
            TrainingEventType.PULL_START: 'D',  # diamond
            TrainingEventType.REST_START: 's',  # square (more visible than vline)
            TrainingEventType.REST_END: 'p',  # pentagon (more visible than hline)
            TrainingEventType.HAND_SWITCH: 'P',  # Plus sign for hand switch (more visible)
            TrainingEventType.REP_FAILED: 'X',  # X marker (matches custom display)
            TrainingEventType.PULL_COMPLETE: '*',  # star
            TrainingEventType.PULL_FAILED: 'x',  # x
            # TrainingEventType.REP_SKIP: 'D',  # REMOVED: Consolidated into REP_FAILED
            TrainingEventType.SESSION_PAUSE: 'P',  # plus
            TrainingEventType.SESSION_RESUME: '+',  # plus
            TrainingEventType.REST_DURATION: 'H',  # hexagon (uppercase for bigger)
        }
        return markers.get(event_type, 'o')
    
    def _get_event_label(self, event: TrainingEvent) -> str:
        """Get detailed label for event including payload information"""
        if event.event_type == TrainingEventType.REP_FAILED and event.payload is not None:
            failure_types = {
                1: "FAILED:GRACE_EXPIRED", 
                2: "FAILED:ABANDONED_HOLD", 
                3: "FAILED:ABANDONED_REST_REP", 
                4: "FAILED:ABANDONED_REST_SET", 
                5: "FAILED:ABANDONED_GENERAL"
            }
            return failure_types.get(event.payload, f"REP_FAILED({event.payload})")
        elif event.event_type == TrainingEventType.HAND_SWITCH and event.payload is not None:
            hands = {0: "→LEFT", 1: "→RIGHT", 2: "→NONE"}
            return hands.get(event.payload, "HAND_SWITCH")
        elif event.event_type == TrainingEventType.REST_DURATION and event.payload is not None:
            return f"REST:{event.payload}s"
        else:
            return event.event_type.name
    
    def _get_event_color(self, event_type: TrainingEventType) -> str:
        """Get color for event type"""
        colors = {
            # Removed: SET_START and SET_COMPLETE (redundant with rep tracking)
            TrainingEventType.REP_START: 'lime', 
            TrainingEventType.REP_COMPLETE: 'green',
            TrainingEventType.PULL_START: 'lightblue',
            TrainingEventType.REST_START: 'orange',
            TrainingEventType.REST_END: 'yellow',
            TrainingEventType.HAND_SWITCH: 'blue',
            TrainingEventType.REP_FAILED: 'red',
            TrainingEventType.PULL_COMPLETE: 'darkgreen',
            TrainingEventType.PULL_FAILED: 'darkred',
            # TrainingEventType.REP_SKIP: 'orange',  # REMOVED: Consolidated into REP_FAILED
            TrainingEventType.SESSION_PAUSE: 'gray',
            TrainingEventType.SESSION_RESUME: 'lightgray',
            TrainingEventType.REST_DURATION: 'cyan',
        }
        return colors.get(event_type, 'black')
    
    def clear_input(self):
        """Clear input field"""
        self.blob_entry.delete("1.0", tk.END)
    
    def run(self):
        """Start the application"""
        self.root.mainloop()


if __name__ == "__main__":
    print("🚀 Starting Forma Training Temporal Data Visualizer")
    app = TemporalDataVisualizerApp()
    app.run()