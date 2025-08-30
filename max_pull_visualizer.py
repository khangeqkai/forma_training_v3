#!/usr/bin/env python3
"""
Max Pull Session Temporal Data Visualizer
Decompresses and visualizes RLE+Delta compressed max pull training data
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


@dataclass
class ForceSample:
    timestamp_ms: float
    force_kg: float
    hand: HandSelection
    
    def __str__(self):
        return f"[{self.timestamp_ms:7.1f}ms] {self.force_kg:5.1f}kg ({self.hand.name})"


@dataclass
class RestPeriod:
    start_time_ms: float
    end_time_ms: float
    duration_seconds: float
    
    def __str__(self):
        return f"Rest: {self.duration_seconds:.1f}s ({self.start_time_ms:.1f}-{self.end_time_ms:.1f}ms)"


@dataclass
class DecompressedMaxPullData:
    force_samples: List[ForceSample]
    rest_periods: List[RestPeriod]
    session_stats: Dict
    sample_rate_hz: int = 60


class RleDeltaDecompressor:
    """Decompresses Max Pull RLE+Delta compressed temporal data blobs"""
    
    # Constants from Flutter service
    NOISE_THRESHOLD = 5.0  # kg - below this is treated as 0
    SCALE_FACTOR = 10.0    # Convert to 0.1kg precision
    
    # Stream tags
    TAG_ZERO_RUN = 0x00
    TAG_ACTIVE_SAMPLE = 0x01
    
    @staticmethod
    def decompress_blob(blob_data: str) -> Optional[DecompressedMaxPullData]:
        """
        Decompress base64-encoded RLE+Delta compressed max pull data
        Args:
            blob_data: Base64-encoded GZIP compressed RLE+Delta binary data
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
            
            # Base64 decoded data should be Zstd compressed
            print(f"🔍 Base64 decoded data first 10 bytes: {compressed_binary[:10]}")
            print(f"🔍 Base64 decoded data as hex: {compressed_binary[:10].hex()}")
            
            # New pipeline: Base64 → Zstd → RLE+Delta
            print("🔍 Attempting Zstd decompression...")
            try:
                dctx = zstd.ZstdDecompressor()
                binary_stream = dctx.decompress(compressed_binary)
                print(f"✅ Zstd decompress successful: {len(binary_stream)} bytes")
                print(f"🔍 RLE+Delta stream first 10 bytes: {binary_stream[:10]}")
                print(f"🔍 RLE+Delta stream as hex: {binary_stream[:10].hex()}")
            except Exception as zstd_error:
                print(f"❌ Zstd decompress failed: {zstd_error}")
                print("🔍 Trying raw binary data as fallback")
                binary_stream = compressed_binary
            
            # Decompress RLE+Delta stream
            samples = RleDeltaDecompressor._decompress_rle_delta(binary_stream)
            if not samples:
                print("❌ Failed to decompress RLE+Delta stream")
                return None
            
            # Extract rest periods
            rest_periods = RleDeltaDecompressor._extract_rest_periods(samples)
            
            # Calculate session statistics
            stats = RleDeltaDecompressor._calculate_stats(samples, rest_periods)
            
            print(f"✅ Decompressed: {len(samples)} force samples, {len(rest_periods)} rest periods")
            
            return DecompressedMaxPullData(
                force_samples=samples,
                rest_periods=rest_periods,
                session_stats=stats
            )
            
        except Exception as e:
            print(f"❌ Decompression error: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _decompress_rle_delta(binary_stream: bytes) -> Optional[List[ForceSample]]:
        """Decompress RLE+Delta compressed data back to force samples"""
        try:
            samples = []
            offset = 0
            last_active_value = 0
            timestamp_ms = 0.0
            sample_interval_ms = 1000.0 / 60.0  # 60Hz = 16.67ms per sample
            
            print(f"📊 [RLE-Delta] Decompressing {len(binary_stream)} bytes")
            
            while offset < len(binary_stream):
                if offset >= len(binary_stream):
                    break
                    
                tag = binary_stream[offset]
                offset += 1
                
                if tag == RleDeltaDecompressor.TAG_ZERO_RUN:
                    # Read run length
                    run_length, offset = RleDeltaDecompressor._read_varint(binary_stream, offset)
                    
                    # Emit N zero samples
                    for i in range(run_length):
                        samples.append(ForceSample(
                            timestamp_ms=timestamp_ms,
                            force_kg=0.0,
                            hand=HandSelection.NONE
                        ))
                        timestamp_ms += sample_interval_ms
                        
                elif tag == RleDeltaDecompressor.TAG_ACTIVE_SAMPLE:
                    # Read packed data
                    packed, offset = RleDeltaDecompressor._read_varint(binary_stream, offset)
                    
                    # Extract side bit and delta
                    side_bit = packed & 1
                    zigzag_delta = packed >> 1
                    delta = RleDeltaDecompressor._zigzag_decode(zigzag_delta)
                    
                    # Reconstruct value
                    value = last_active_value + delta
                    last_active_value = value
                    
                    # Convert back to kg
                    force_kg = value / RleDeltaDecompressor.SCALE_FACTOR
                    hand = HandSelection.LEFT if side_bit == 0 else HandSelection.RIGHT
                    
                    samples.append(ForceSample(
                        timestamp_ms=timestamp_ms,
                        force_kg=force_kg,
                        hand=hand
                    ))
                    timestamp_ms += sample_interval_ms
                    
                else:
                    print(f"⚠️ [RLE-Delta] Unknown tag: 0x{tag:02x} at offset {offset-1}")
                    print(f"🔍 [RLE-Delta] Next 20 bytes: {binary_stream[offset-1:offset+19].hex()}")
                    print(f"🔍 [RLE-Delta] Trying to continue parsing...")
                    # Don't break immediately - might be data corruption, try to continue
                    continue
            
            print(f"📊 [RLE-Delta] Decompressed {len(samples)} samples")
            return samples
            
        except Exception as e:
            print(f"❌ [RLE-Delta] Decompression failed: {e}")
            import traceback
            traceback.print_exc()
            return None
    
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
    def _calculate_stats(samples: List[ForceSample], rest_periods: List[RestPeriod]) -> Dict:
        """Calculate session statistics"""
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


class MaxPullVisualizerApp:
    """Main GUI application for visualizing max pull temporal data"""
    
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("Max Pull Session Temporal Data Visualizer")
        self.root.geometry("1400x900")
        
        self.data: Optional[DecompressedMaxPullData] = None
        self.setup_ui()
    
    def setup_ui(self):
        """Setup the user interface"""
        # Main frame
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Input section
        input_frame = ttk.LabelFrame(main_frame, text="Max Pull Temporal Data Blob Input", padding=10)
        input_frame.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Label(input_frame, text="Paste max pull temporal data blob (base64, Zstd+RLE+Delta compressed):").pack(anchor=tk.W)
        
        self.blob_entry = scrolledtext.ScrolledText(input_frame, height=4, width=80)
        self.blob_entry.pack(fill=tk.X, pady=5)
        
        button_frame = ttk.Frame(input_frame)
        button_frame.pack(fill=tk.X)
        
        ttk.Button(button_frame, text="Analyze Max Pull Data", command=self.analyze_blob).pack(side=tk.LEFT)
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
        
        # Matplotlib figure with force data and rest periods
        self.fig, (self.ax_rest, self.ax_force) = plt.subplots(2, 1, figsize=(12, 8), 
                                                               gridspec_kw={'height_ratios': [1, 3]})
        self.canvas = FigureCanvasTkAgg(self.fig, self.chart_frame)
        self.canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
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
        self.notebook.add(self.samples_frame, text="Raw Samples")
        
        self.samples_text = scrolledtext.ScrolledText(self.samples_frame, height=20, font=("Courier", 9))
        self.samples_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
    
    def analyze_blob(self):
        """Analyze the input blob data"""
        blob_data = self.blob_entry.get("1.0", tk.END).strip()
        
        if not blob_data:
            messagebox.showerror("Error", "Please paste max pull temporal data blob")
            return
        
        try:
            # Try to decompress
            self.data = RleDeltaDecompressor.decompress_blob(blob_data)
            
            if not self.data:
                messagebox.showerror("Error", "Failed to decompress max pull blob data")
                return
            
            # Update all tabs
            self.update_overview()
            self.update_force_chart()
            self.update_rest_analysis()
            self.update_samples()
            
            messagebox.showinfo("Success", f"Successfully analyzed max pull data!\n"
                              f"Force samples: {len(self.data.force_samples):,}\n"
                              f"Rest periods: {len(self.data.rest_periods)}\n"
                              f"Session duration: {self.data.session_stats.get('total_duration_s', 0):.1f}s")
            
        except Exception as e:
            messagebox.showerror("Error", f"Analysis failed: {str(e)}")
    
    def update_overview(self):
        """Update overview tab"""
        if not self.data:
            return
        
        overview = []
        overview.append("=== MAX PULL SESSION ANALYSIS ===\n")
        
        stats = self.data.session_stats
        samples = self.data.force_samples
        rest_periods = self.data.rest_periods
        
        # Basic session info
        overview.append(f"📊 SESSION OVERVIEW:")
        overview.append(f"  • Total duration: {stats.get('total_duration_s', 0):.1f} seconds")
        overview.append(f"  • Effort time: {stats.get('total_effort_s', 0):.1f}s ({stats.get('effort_percentage', 0):.1f}%)")
        overview.append(f"  • Rest time: {stats.get('total_rest_s', 0):.1f}s")
        overview.append(f"  • Effort periods: {stats.get('effort_periods', 0)}")
        overview.append("")
        
        # Force data stats
        overview.append(f"🏋️ FORCE DATA:")
        overview.append(f"  • Total samples: {stats.get('total_samples', 0):,} ({stats.get('total_samples', 0) // 60:.0f}s at 60Hz)")
        overview.append(f"  • Active samples: {stats.get('active_samples', 0):,}")
        overview.append(f"  • Zero/rest samples: {stats.get('zero_samples', 0):,}")
        overview.append("")
        
        # Max pull values
        overview.append(f"💪 MAX PULL VALUES:")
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
        
        self.overview_text.delete("1.0", tk.END)
        self.overview_text.insert("1.0", "\n".join(overview))
    
    def update_force_chart(self):
        """Update force data chart"""
        if not self.data:
            return
        
        self.ax_rest.clear()
        self.ax_force.clear()
        
        samples = self.data.force_samples
        if not samples:
            return
        
        # Time axis in seconds
        times = [s.timestamp_ms / 1000.0 for s in samples]
        forces = [s.force_kg for s in samples]
        hands = [s.hand for s in samples]
        
        # Separate by hand
        left_times = [t for t, h in zip(times, hands) if h == HandSelection.LEFT]
        left_forces = [f for f, h in zip(forces, hands) if h == HandSelection.LEFT]
        right_times = [t for t, h in zip(times, hands) if h == HandSelection.RIGHT]
        right_forces = [f for f, h in zip(forces, hands) if h == HandSelection.RIGHT]
        zero_times = [t for t, h in zip(times, hands) if h == HandSelection.NONE]
        zero_forces = [f for f, h in zip(forces, hands) if h == HandSelection.NONE]
        
        # Plot force data
        if left_times:
            self.ax_force.plot(left_times, left_forces, 'b-', label='Left Hand', alpha=0.8, linewidth=1)
        if right_times:
            self.ax_force.plot(right_times, right_forces, 'r-', label='Right Hand', alpha=0.8, linewidth=1)
        if zero_times:
            self.ax_force.plot(zero_times, zero_forces, 'gray', alpha=0.3, linewidth=0.5, label='Rest')
        
        self.ax_force.set_ylabel('Force (kg)')
        self.ax_force.set_xlabel('Time (seconds)')
        self.ax_force.set_title('Max Pull Force Over Time')
        self.ax_force.grid(True, alpha=0.3)
        self.ax_force.legend()
        
        # Create rest period overlay
        self._create_rest_overlay(times)
        
        self.fig.tight_layout()
        self.canvas.draw()
    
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
        """Update raw samples tab"""
        if not self.data:
            return
        
        samples_text = []
        samples_text.append("=== RAW FORCE SAMPLES ===\n")
        samples_text.append(f"Showing first 200 samples (total: {len(self.data.force_samples):,})\n")
        
        for i, sample in enumerate(self.data.force_samples[:200]):
            time_s = sample.timestamp_ms / 1000.0
            samples_text.append(f"{i+1:4d}. [{time_s:7.2f}s] {sample.force_kg:6.1f}kg {sample.hand.name:5s}")
        
        if len(self.data.force_samples) > 200:
            samples_text.append(f"\n... and {len(self.data.force_samples) - 200:,} more samples")
        
        self.samples_text.delete("1.0", tk.END)
        self.samples_text.insert("1.0", "\n".join(samples_text))
    
    def clear_input(self):
        """Clear input field"""
        self.blob_entry.delete("1.0", tk.END)
    
    def run(self):
        """Start the application"""
        self.root.mainloop()


if __name__ == "__main__":
    print("🚀 Starting Max Pull Session Temporal Data Visualizer")
    app = MaxPullVisualizerApp()
    app.run()