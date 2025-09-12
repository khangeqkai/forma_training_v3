#!/usr/bin/env python3
"""
Simplified Endurance Rep Breakdown Visualizer
Visualizes simplified single-stream compressed endurance rep data
(Force-only data with 5kg threshold filtering)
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


@dataclass
class SimpleForceSample:
    timestamp_ms: float
    force_kg: float
    
    def __str__(self):
        return f"[{self.timestamp_ms:7.1f}ms] {self.force_kg:5.1f}kg"


@dataclass
class DecompressedRepData:
    force_samples: List[SimpleForceSample]
    max_force: float
    session_stats: Dict
    compression_analysis: Dict
    sample_rate_hz: int = 60


class SimplifiedEnduranceDecompressor:
    """Decompresses simplified single-stream compressed rep data"""
    
    # Constants from Flutter service
    SCALE_FACTOR = 10.0    # Convert to 0.1kg precision
    
    # Force stream tags (force-only, no hand bits)
    TAG_ZERO_RUN = 0x00
    TAG_ACTIVE_SAMPLE = 0x01
    
    @staticmethod
    def decompress_blob(blob_data: str) -> Optional[DecompressedRepData]:
        """
        Decompress base64-encoded simplified compressed rep data
        Args:
            blob_data: Base64-encoded Zstd compressed single-stream binary data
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
            
            # Check if data is Zstd compressed or raw single-stream
            # Zstd magic number is 0xFD2FB528 (little-endian: 28B52FFD)
            if len(compressed_binary) >= 4 and compressed_binary[:4] == b'\x28\xB5\x2F\xFD':
                print("🔍 Attempting Zstd decompression...")
                try:
                    dctx = zstd.ZstdDecompressor()
                    binary_stream = dctx.decompress(compressed_binary)
                    print(f"✅ Zstd decompress successful: {len(binary_stream)} bytes")
                    print(f"🔍 Single-stream first 10 bytes: {binary_stream[:10]}")
                    print(f"🔍 Single-stream as hex: {binary_stream[:10].hex()}")
                except Exception as zstd_error:
                    print(f"❌ Zstd decompress failed: {zstd_error}")
                    return None
            else:
                print("🔍 Data appears to be raw single-stream (no Zstd compression)")
                binary_stream = compressed_binary
            
            # Decompress simplified force-only data stream 
            forces = SimplifiedEnduranceDecompressor._decompress_force_stream(binary_stream)
            if not forces:
                print("❌ Failed to decompress force stream")
                return None
            
            # Create simplified force samples
            samples = []
            for i, force in enumerate(forces):
                timestamp_ms = i * (1000.0 / 60.0)  # 60Hz
                samples.append(SimpleForceSample(
                    timestamp_ms=timestamp_ms,
                    force_kg=force
                ))
            
            # Calculate session statistics
            stats = SimplifiedEnduranceDecompressor._calculate_stats(samples)
            
            # Calculate max force
            max_force = max(s.force_kg for s in samples) if samples else 0.0
            
            print(f"✅ Decompressed: {len(samples)} force samples, max force: {max_force:.1f}kg")
            
            # Create compression analysis
            compression_analysis = SimplifiedEnduranceDecompressor._create_compression_analysis(
                original_blob_size=len(compressed_binary),
                decompressed_size=len(binary_stream),
                samples=samples
            )
            
            return DecompressedRepData(
                force_samples=samples,
                max_force=max_force,
                session_stats=stats,
                compression_analysis=compression_analysis
            )
            
        except Exception as e:
            print(f"❌ Decompression error: {e}")
            import traceback
            traceback.print_exc()
            return None
    
    @staticmethod
    def _decompress_force_stream(force_stream: bytes) -> Optional[List[float]]:
        """Decompress simplified force-only data stream using RLE+Delta"""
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
                
                if tag == SimplifiedEnduranceDecompressor.TAG_ZERO_RUN:
                    # Read run length
                    run_length, offset = SimplifiedEnduranceDecompressor._read_varint(force_stream, offset)
                    
                    # Emit N zero samples
                    for i in range(run_length):
                        forces.append(0.0)
                        
                elif tag == SimplifiedEnduranceDecompressor.TAG_ACTIVE_SAMPLE:
                    # Read zigzag delta (simplified - pure force)
                    zigzag_delta, offset = SimplifiedEnduranceDecompressor._read_varint(force_stream, offset)
                    delta = SimplifiedEnduranceDecompressor._zigzag_decode(zigzag_delta)
                    
                    # Reconstruct value
                    value = last_active_value + delta
                    last_active_value = value
                    
                    # Convert back to kg
                    force_kg = value / SimplifiedEnduranceDecompressor.SCALE_FACTOR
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
    def _calculate_stats(samples: List[SimpleForceSample]) -> Dict:
        """Calculate simplified session statistics"""
        if not samples:
            return {}
        
        # Filter meaningful samples (> 0)
        active_samples = [s for s in samples if s.force_kg > 0]
        meaningful_samples = [s for s in samples if s.force_kg >= 5.0]  # Above 5kg threshold
        
        # Basic stats
        total_duration_s = samples[-1].timestamp_ms / 1000.0 if samples else 0
        
        # Force stats
        all_forces = [s.force_kg for s in active_samples]
        meaningful_forces = [s.force_kg for s in meaningful_samples]
        
        return {
            'total_samples': len(samples),
            'active_samples': len(active_samples),
            'meaningful_samples': len(meaningful_samples),
            'zero_samples': len(samples) - len(active_samples),
            
            'total_duration_s': total_duration_s,
            'meaningful_duration_s': len(meaningful_samples) / 60.0,  # At 60Hz
            
            'max_force_overall': max(all_forces) if all_forces else 0,
            'max_force_meaningful': max(meaningful_forces) if meaningful_forces else 0,
            'avg_force_overall': sum(all_forces) / len(all_forces) if all_forces else 0,
            'avg_force_meaningful': sum(meaningful_forces) / len(meaningful_forces) if meaningful_forces else 0,
            
            'meaningful_percentage': (len(meaningful_samples) / len(samples) * 100) if samples else 0,
            'active_percentage': (len(active_samples) / len(samples) * 100) if samples else 0,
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
        samples: List[SimpleForceSample]
    ) -> Dict:
        """Create compression analysis for simplified single-stream data"""
        
        # Calculate compression metrics
        compression_ratio = (1 - (original_blob_size / decompressed_size)) * 100 if decompressed_size > 0 else 0
        
        # Analyze force data efficiency
        active_samples = [s for s in samples if s.force_kg > 0]
        meaningful_samples = [s for s in samples if s.force_kg >= 5.0]
        zero_samples = [s for s in samples if s.force_kg == 0]
        
        # Estimate uncompressed sizes for comparison
        # Each sample would be: 8 bytes (timestamp) + 4 bytes (force) = 12 bytes
        uncompressed_force_size = len(samples) * 12
        force_compression_ratio = (1 - (decompressed_size / uncompressed_force_size)) * 100 if uncompressed_force_size > 0 else 0
        
        # Calculate data efficiency metrics
        zero_percentage = (len(zero_samples) / len(samples)) * 100 if samples else 0
        active_percentage = (len(active_samples) / len(samples)) * 100 if samples else 0
        meaningful_percentage = (len(meaningful_samples) / len(samples)) * 100 if samples else 0
        
        return {
            # Overall compression metrics
            'original_blob_size_bytes': original_blob_size,
            'decompressed_size_bytes': decompressed_size,
            'compression_ratio_percent': round(compression_ratio, 2),
            
            # Force data analysis
            'total_force_samples': len(samples),
            'active_force_samples': len(active_samples),
            'meaningful_force_samples': len(meaningful_samples),
            'zero_force_samples': len(zero_samples),
            
            'zero_reading_percentage': round(zero_percentage, 1),
            'active_reading_percentage': round(active_percentage, 1),
            'meaningful_reading_percentage': round(meaningful_percentage, 1),
            
            'estimated_uncompressed_force_size_bytes': uncompressed_force_size,
            'force_compression_ratio_percent': round(force_compression_ratio, 2),
            
            # Efficiency metrics
            'bytes_per_minute': round(original_blob_size / (len(samples) / (60 * 60)), 1) if samples else 0,
            'compression_efficiency_score': round((decompressed_size / original_blob_size), 1) if original_blob_size > 0 else 0,
        }


class SimplifiedEnduranceVisualizerApp:
    """Main GUI application for visualizing simplified endurance rep data"""
    
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("SIMPLIFIED Endurance Rep Breakdown Visualizer (Force-Only)")
        self.root.geometry("1200x800")
        
        self.data: Optional[DecompressedRepData] = None
        self.setup_ui()
    
    def setup_ui(self):
        """Setup the user interface"""
        # Main frame
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Input section
        input_frame = ttk.LabelFrame(main_frame, text="SIMPLIFIED Endurance Rep Data Input (Force-Only)", padding=10)
        input_frame.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Label(input_frame, text="Paste simplified endurance rep data blob (base64, Zstd compressed):").pack(anchor=tk.W)
        
        self.blob_entry = scrolledtext.ScrolledText(input_frame, height=4, width=80)
        self.blob_entry.pack(fill=tk.X, pady=5)
        
        button_frame = ttk.Frame(input_frame)
        button_frame.pack(fill=tk.X)
        
        ttk.Button(button_frame, text="Analyze SIMPLIFIED Rep Data", command=self.analyze_blob).pack(side=tk.LEFT)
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
        
        # Matplotlib figure with force chart
        self.fig, self.ax_force = plt.subplots(1, 1, figsize=(12, 6))
        self.canvas = FigureCanvasTkAgg(self.fig, self.chart_frame)
        self.canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True)
    
    def setup_samples_tab(self):
        """Setup raw samples tab"""
        self.samples_frame = ttk.Frame(self.notebook)
        self.notebook.add(self.samples_frame, text="Raw Data")
        
        self.samples_text = scrolledtext.ScrolledText(self.samples_frame, height=20, font=("Courier", 9))
        self.samples_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
    
    def analyze_blob(self):
        """Analyze the input blob data"""
        blob_data = self.blob_entry.get("1.0", tk.END).strip()
        
        if not blob_data:
            messagebox.showerror("Error", "Please paste endurance rep data blob")
            return
        
        try:
            # Try to decompress
            self.data = SimplifiedEnduranceDecompressor.decompress_blob(blob_data)
            
            if not self.data:
                messagebox.showerror("Error", "Failed to decompress endurance rep blob data")
                return
            
            # Update all tabs
            self.update_overview()
            self.update_force_chart()
            self.update_samples()
            
            messagebox.showinfo("Success", f"Successfully analyzed rep data!\n"
                              f"Force samples: {len(self.data.force_samples):,}\n"
                              f"Max force: {self.data.max_force:.1f}kg\n"
                              f"Meaningful samples (≥5kg): {self.data.session_stats.get('meaningful_samples', 0):,}\n"
                              f"Rep duration: {self.data.session_stats.get('total_duration_s', 0):.1f}s")
            
        except Exception as e:
            messagebox.showerror("Error", f"Analysis failed: {str(e)}")
    
    def update_overview(self):
        """Update overview tab"""
        if not self.data:
            return
        
        overview = []
        overview.append("=== SIMPLIFIED ENDURANCE REP BREAKDOWN ANALYSIS (Force-Only) ===\n")
        
        stats = self.data.session_stats
        
        # Basic session info
        overview.append(f"📊 REP OVERVIEW:")
        overview.append(f"  • Total duration: {stats.get('total_duration_s', 0):.1f} seconds")
        overview.append(f"  • Meaningful duration: {stats.get('meaningful_duration_s', 0):.1f}s (≥5kg threshold)")
        overview.append(f"  • Max force achieved: {self.data.max_force:.1f}kg")
        overview.append("")
        
        # 5kg threshold analysis
        overview.append(f"🎯 5KG THRESHOLD ANALYSIS:")
        overview.append(f"  • Total samples: {stats.get('total_samples', 0):,}")
        overview.append(f"  • Meaningful samples (≥5kg): {stats.get('meaningful_samples', 0):,} ({stats.get('meaningful_percentage', 0):.1f}%)")
        overview.append(f"  • Active samples (>0kg): {stats.get('active_samples', 0):,} ({stats.get('active_percentage', 0):.1f}%)")
        overview.append(f"  • Zero/rest samples: {stats.get('zero_samples', 0):,}")
        
        # Determine if rep would be saved
        meaningful_samples = stats.get('meaningful_samples', 0)
        if meaningful_samples > 0:
            overview.append(f"  • ✅ REP WOULD BE SAVED (contains meaningful data ≥5kg)")
        else:
            overview.append(f"  • ❌ REP WOULD BE DISCARDED (no meaningful data ≥5kg)")
        overview.append("")
        
        # Force analysis
        overview.append(f"💪 FORCE ANALYSIS:")
        overview.append(f"  • Overall max: {stats.get('max_force_overall', 0):.1f}kg")
        overview.append(f"  • Meaningful max (≥5kg): {stats.get('max_force_meaningful', 0):.1f}kg")
        overview.append(f"  • Overall average: {stats.get('avg_force_overall', 0):.1f}kg")
        overview.append(f"  • Meaningful average (≥5kg): {stats.get('avg_force_meaningful', 0):.1f}kg")
        overview.append("")
        
        # Compression analysis
        if hasattr(self.data, 'compression_analysis') and self.data.compression_analysis:
            ca = self.data.compression_analysis
            overview.append(f"🗜️ COMPRESSION ANALYSIS:")
            overview.append(f"  • Original blob size: {ca.get('original_blob_size_bytes', 0):,} bytes")
            overview.append(f"  • Decompressed size: {ca.get('decompressed_size_bytes', 0):,} bytes")
            overview.append(f"  • Compression ratio: {ca.get('compression_ratio_percent', 0):.1f}% space saved")
            overview.append(f"  • Force compression vs uncompressed: {ca.get('force_compression_ratio_percent', 0):.1f}%")
            overview.append(f"  • Estimated uncompressed: {ca.get('estimated_uncompressed_force_size_bytes', 0):,} bytes")
            overview.append("")
            
            overview.append(f"📈 EFFICIENCY METRICS:")
            overview.append(f"  • Data rate: {ca.get('bytes_per_minute', 0):.1f} bytes/minute")
            overview.append(f"  • Compression efficiency: {ca.get('compression_efficiency_score', 0):.1f}x reduction")
            overview.append("")
        
        # Sample breakdown
        overview.append(f"📊 DATA BREAKDOWN:")
        overview.append(f"  • Meaningful readings: {stats.get('meaningful_reading_percentage', 0):.1f}% (≥5kg)")
        overview.append(f"  • Active readings: {stats.get('active_reading_percentage', 0):.1f}% (>0kg)")
        overview.append(f"  • Zero readings: {stats.get('zero_reading_percentage', 0):.1f}% (rest periods)")
        overview.append("")
        
        # First few samples
        if self.data.force_samples:
            overview.append(f"🔍 SAMPLE PREVIEW (first 10):")
            for i, sample in enumerate(self.data.force_samples[:10]):
                time_s = sample.timestamp_ms / 1000
                status = "✅ MEANINGFUL" if sample.force_kg >= 5.0 else "⭕ ACTIVE" if sample.force_kg > 0 else "➖ REST"
                overview.append(f"    {i+1:2d}. [{time_s:6.2f}s] {sample.force_kg:6.1f}kg {status}")
            if len(self.data.force_samples) > 10:
                overview.append(f"    ... and {len(self.data.force_samples) - 10} more samples")
        
        self.overview_text.delete("1.0", tk.END)
        self.overview_text.insert("1.0", "\n".join(overview))
    
    def update_force_chart(self):
        """Update force data chart with 5kg threshold line"""
        if not self.data:
            return
        
        self.ax_force.clear()
        
        samples = self.data.force_samples
        if not samples:
            return
        
        # Time axis in seconds
        times = [s.timestamp_ms / 1000.0 for s in samples]
        forces = [s.force_kg for s in samples]
        
        # Separate samples by meaningful threshold
        meaningful_times = [t for t, f in zip(times, forces) if f >= 5.0]
        meaningful_forces = [f for t, f in zip(times, forces) if f >= 5.0]
        
        active_times = [t for t, f in zip(times, forces) if 0 < f < 5.0]
        active_forces = [f for t, f in zip(times, forces) if 0 < f < 5.0]
        
        # Plot force data with threshold coloring
        if meaningful_times:
            self.ax_force.scatter(meaningful_times, meaningful_forces, c='green', s=2, 
                                alpha=0.8, label='Meaningful (≥5kg)', zorder=3)
        
        if active_times:
            self.ax_force.scatter(active_times, active_forces, c='orange', s=2, 
                                alpha=0.6, label='Active (<5kg)', zorder=2)
        
        # Plot all data as connected line for continuity
        self.ax_force.plot(times, forces, 'lightgray', linewidth=0.5, alpha=0.5, zorder=1)
        
        # Add 5kg threshold line
        if times:
            self.ax_force.axhline(y=5.0, color='red', linestyle='--', linewidth=2, 
                                alpha=0.7, label='5kg Save Threshold')
        
        # Add max force annotation
        if self.data.max_force > 0:
            max_time = times[forces.index(self.data.max_force)]
            self.ax_force.annotate(f'Max: {self.data.max_force:.1f}kg', 
                                 xy=(max_time, self.data.max_force),
                                 xytext=(10, 10), textcoords='offset points',
                                 bbox=dict(boxstyle='round,pad=0.5', fc='yellow', alpha=0.7),
                                 arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
        
        self.ax_force.set_ylabel('Force (kg)')
        self.ax_force.set_xlabel('Time (seconds)')
        self.ax_force.set_title('SIMPLIFIED Endurance Rep: Force Data with 5kg Threshold')
        self.ax_force.grid(True, alpha=0.3)
        self.ax_force.legend()
        
        self.fig.tight_layout()
        self.canvas.draw()
    
    def update_samples(self):
        """Update raw samples tab with grouping and threshold analysis"""
        if not self.data:
            return
        
        samples_text = []
        samples_text.append("=== RAW FORCE SAMPLES (GROUPED BY VALUE) ===\n")
        samples_text.append(f"Total samples: {len(self.data.force_samples):,}")
        samples_text.append(f"Max force: {self.data.max_force:.1f}kg")
        samples_text.append(f"Meaningful samples (≥5kg): {self.data.session_stats.get('meaningful_samples', 0):,}")
        samples_text.append(f"Rep would be {'SAVED' if self.data.session_stats.get('meaningful_samples', 0) > 0 else 'DISCARDED'}\n")
        
        if self.data.force_samples:
            i = 0
            while i < len(self.data.force_samples):
                current_sample = self.data.force_samples[i]
                start_index = i
                start_time = current_sample.timestamp_ms / 1000.0
                
                # Find consecutive samples with same force
                while (i < len(self.data.force_samples) and 
                       abs(self.data.force_samples[i].force_kg - current_sample.force_kg) < 0.1):
                    i += 1
                
                end_index = i - 1
                end_time = self.data.force_samples[end_index].timestamp_ms / 1000.0
                count = end_index - start_index + 1
                
                # Determine sample status
                if current_sample.force_kg >= 5.0:
                    status = "✅ MEANINGFUL"
                elif current_sample.force_kg > 0:
                    status = "⭕ ACTIVE"
                else:
                    status = "➖ REST"
                
                if count == 1:
                    # Single sample
                    samples_text.append(f"{start_index+1:4d}. [{start_time:7.2f}s] {current_sample.force_kg:6.1f}kg {status}")
                else:
                    # Grouped samples
                    samples_text.append(f"{start_index+1:4d}-{end_index+1:4d} ({count:3d}x): [{start_time:7.2f}s-{end_time:7.2f}s] {current_sample.force_kg:6.1f}kg {status}")
        
        self.samples_text.delete("1.0", tk.END)
        self.samples_text.insert("1.0", "\n".join(samples_text))
    
    def clear_input(self):
        """Clear input field"""
        self.blob_entry.delete("1.0", tk.END)
    
    def run(self):
        """Start the application"""
        self.root.mainloop()


if __name__ == "__main__":
    print("🚀 Starting Simplified Endurance Rep Breakdown Visualizer")
    app = SimplifiedEnduranceVisualizerApp()
    app.run()