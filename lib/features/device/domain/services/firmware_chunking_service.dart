import 'dart:typed_data';
import 'dart:math' as math;

/// Service for chunking firmware data for BLE transmission
/// Handles MTU-based chunking for optimal transfer speeds
class FirmwareChunkingService {
  // Default MTU size if negotiation fails
  static const int defaultMtu = 23;
  
  // Preferred MTU size for optimal performance
  static const int preferredMtu = 512;
  
  // BLE header overhead (3 bytes)
  static const int bleHeaderSize = 3;
  
  // Minimum and maximum chunk sizes
  static const int minChunkSize = defaultMtu - bleHeaderSize; // 20 bytes
  static const int maxChunkSize = preferredMtu - bleHeaderSize; // 509 bytes

  /// Calculate optimal chunk size based on negotiated MTU
  static int calculateChunkSize(int mtu) {
    // Ensure MTU is within reasonable bounds
    final safeMtu = math.max(defaultMtu, math.min(mtu, preferredMtu));
    
    // Calculate chunk size (MTU - BLE header overhead)
    final chunkSize = safeMtu - bleHeaderSize;
    
    // Ensure chunk size is within bounds
    return math.max(minChunkSize, math.min(chunkSize, maxChunkSize));
  }

  /// Split firmware data into chunks for BLE transmission
  static List<Uint8List> chunkFirmware(Uint8List firmwareData, int mtu) {
    final chunkSize = calculateChunkSize(mtu);
    final chunks = <Uint8List>[];
    
    for (int offset = 0; offset < firmwareData.length; offset += chunkSize) {
      final end = math.min(offset + chunkSize, firmwareData.length);
      final chunk = firmwareData.sublist(offset, end);
      chunks.add(Uint8List.fromList(chunk));
    }
    
    return chunks;
  }

  /// Calculate total number of chunks needed
  static int calculateTotalChunks(int firmwareSize, int mtu) {
    final chunkSize = calculateChunkSize(mtu);
    return (firmwareSize / chunkSize).ceil();
  }

  /// Calculate estimated transfer time
  static Duration estimateTransferTime(
    int firmwareSize,
    int mtu, {
    double connectionInterval = 30.0, // milliseconds (typical BLE interval)
    double writeSuccessRate = 0.95, // Account for retries
  }) {
    final totalChunks = calculateTotalChunks(firmwareSize, mtu);
    
    // Time per chunk = connection interval / success rate
    final timePerChunkMs = connectionInterval / writeSuccessRate;
    
    // Total time = chunks * time per chunk + overhead
    final totalTimeMs = totalChunks * timePerChunkMs + 1000; // 1s overhead
    
    return Duration(milliseconds: totalTimeMs.round());
  }

  /// Get transfer statistics for display
  static TransferStats getTransferStats(
    int firmwareSize,
    int mtu, {
    double connectionInterval = 30.0,
    double writeSuccessRate = 0.95,
  }) {
    final chunkSize = calculateChunkSize(mtu);
    final totalChunks = calculateTotalChunks(firmwareSize, mtu);
    final estimatedTime = estimateTransferTime(
      firmwareSize,
      mtu,
      connectionInterval: connectionInterval,
      writeSuccessRate: writeSuccessRate,
    );
    
    // Calculate theoretical throughput
    final bytesPerSecond = firmwareSize / (estimatedTime.inMilliseconds / 1000);
    
    return TransferStats(
      firmwareSize: firmwareSize,
      chunkSize: chunkSize,
      totalChunks: totalChunks,
      estimatedDuration: estimatedTime,
      estimatedThroughput: bytesPerSecond,
    );
  }

  /// Validate chunk integrity during reassembly
  static bool validateChunkSequence(List<Uint8List> chunks, int expectedSize) {
    // Calculate total size of all chunks
    final totalSize = chunks.fold<int>(0, (sum, chunk) => sum + chunk.length);
    
    // Check if total size matches expected firmware size
    return totalSize == expectedSize;
  }

  /// Reassemble chunks back into firmware data (for testing/validation)
  static Uint8List reassembleChunks(List<Uint8List> chunks) {
    final totalSize = chunks.fold<int>(0, (sum, chunk) => sum + chunk.length);
    final result = Uint8List(totalSize);
    
    int offset = 0;
    for (final chunk in chunks) {
      result.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }
    
    return result;
  }

  /// Get progress information for a specific chunk
  static ChunkProgress getChunkProgress(
    int chunkIndex,
    int totalChunks,
    int chunkSize,
    int totalFirmwareSize,
  ) {
    final bytesTransferred = chunkIndex * chunkSize;
    final progressPercentage = (bytesTransferred / totalFirmwareSize * 100)
        .clamp(0, 100)
        .round();
    
    return ChunkProgress(
      chunkIndex: chunkIndex,
      totalChunks: totalChunks,
      bytesTransferred: bytesTransferred,
      totalBytes: totalFirmwareSize,
      progressPercentage: progressPercentage,
    );
  }
}

/// Transfer statistics for firmware chunking
class TransferStats {
  final int firmwareSize;
  final int chunkSize;
  final int totalChunks;
  final Duration estimatedDuration;
  final double estimatedThroughput; // bytes per second

  const TransferStats({
    required this.firmwareSize,
    required this.chunkSize,
    required this.totalChunks,
    required this.estimatedDuration,
    required this.estimatedThroughput,
  });

  String get firmwareSizeFormatted {
    if (firmwareSize < 1024) {
      return '$firmwareSize B';
    } else if (firmwareSize < 1024 * 1024) {
      return '${(firmwareSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(firmwareSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  String get estimatedDurationFormatted {
    if (estimatedDuration.inMinutes < 1) {
      return '${estimatedDuration.inSeconds}s';
    } else {
      final minutes = estimatedDuration.inMinutes;
      final seconds = estimatedDuration.inSeconds % 60;
      return '${minutes}m ${seconds}s';
    }
  }

  String get estimatedThroughputFormatted {
    if (estimatedThroughput < 1024) {
      return '${estimatedThroughput.toStringAsFixed(0)} B/s';
    } else if (estimatedThroughput < 1024 * 1024) {
      return '${(estimatedThroughput / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(estimatedThroughput / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
  }
}

/// Progress information for individual chunks
class ChunkProgress {
  final int chunkIndex;
  final int totalChunks;
  final int bytesTransferred;
  final int totalBytes;
  final int progressPercentage;

  const ChunkProgress({
    required this.chunkIndex,
    required this.totalChunks,
    required this.bytesTransferred,
    required this.totalBytes,
    required this.progressPercentage,
  });

  bool get isComplete => chunkIndex >= totalChunks;
  
  String get progressText => '$chunkIndex / $totalChunks chunks';
  
  String get bytesText {
    String formatBytes(int bytes) {
      if (bytes < 1024) {
        return '$bytes B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    }
    
    return '${formatBytes(bytesTransferred)} / ${formatBytes(totalBytes)}';
  }
}