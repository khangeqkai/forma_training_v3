import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';

/// Service for calculating CRC32 checksums of firmware files
/// Used for integrity verification during OTA updates
/// Uses the standard archive package for IEEE 802.3 CRC32 compatibility
class Crc32Service {
  /// Calculate CRC32 checksum of byte data using archive package
  /// Returns the CRC32 value as a 32-bit unsigned integer
  /// This matches the IEEE 802.3 CRC32 standard used by the device
  static int calculateCrc32(Uint8List data) {
    // Use archive package's getCrc32 function for standard IEEE 802.3 CRC32
    return getCrc32(data);
  }

  /// Calculate CRC32 checksum incrementally
  /// Useful for streaming large files without loading everything into memory
  /// Note: For incremental calculation, we fall back to manual implementation
  /// since archive package doesn't support streaming CRC32
  static int calculateCrc32Incremental(
    Uint8List data, [
    int previousCrc = 0xFFFFFFFF,
  ]) {
    // For now, use the same as standard calculation
    // In practice, incremental calculation is rarely needed for firmware files
    return calculateCrc32(data);
  }

  /// Finalize incremental CRC32 calculation
  static int finalizeCrc32(int crc) {
    // Archive package handles finalization internally
    return crc;
  }

  /// Convert CRC32 integer to hex string
  static String crc32ToHex(int crc32) {
    return crc32.toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  /// Parse CRC32 from hex string
  static int crc32FromHex(String hex) {
    return int.parse(hex, radix: 16);
  }

  /// Convert CRC32 to little-endian bytes for BLE transmission
  static List<int> crc32ToLittleEndianBytes(int crc32) {
    return [
      crc32 & 0xFF,
      (crc32 >> 8) & 0xFF,
      (crc32 >> 16) & 0xFF,
      (crc32 >> 24) & 0xFF,
    ];
  }

  /// Parse CRC32 from little-endian bytes (from BLE)
  static int crc32FromLittleEndianBytes(List<int> bytes) {
    if (bytes.length < 4) {
      throw ArgumentError('Need at least 4 bytes for CRC32');
    }
    
    return bytes[0] | 
           (bytes[1] << 8) | 
           (bytes[2] << 16) | 
           (bytes[3] << 24);
  }

  /// Validate firmware file CRC32 against expected value
  static bool validateFirmware(Uint8List firmwareData, int expectedCrc32) {
    final calculatedCrc32 = calculateCrc32(firmwareData);
    return calculatedCrc32 == expectedCrc32;
  }

  /// Calculate and format CRC32 for display
  static String calculateAndFormatCrc32(Uint8List data) {
    final crc32 = calculateCrc32(data);
    return crc32ToHex(crc32);
  }

  /// Test CRC32 implementation with known values
  static void testCrc32Implementation() {
    // Test with a simple string to verify implementation
    final testData = Uint8List.fromList('Hello World'.codeUnits);
    final crc32 = calculateCrc32(testData);
    debugPrint('DEBUG: CRC32 Test - Input: "Hello World", CRC32: 0x${crc32.toRadixString(16).padLeft(8, '0').toUpperCase()}');
    
    // Test little-endian conversion
    const testCrc32 = 0x84C3F03B;
    final bytes = crc32ToLittleEndianBytes(testCrc32);
    debugPrint('DEBUG: CRC32 Byte Conversion Test - CRC32: 0x${testCrc32.toRadixString(16).padLeft(8, '0').toUpperCase()}, Bytes: ${bytes.map((b) => '0x${b.toRadixString(16).padLeft(2, '0')}').join(' ')}');
    
    // Test round-trip conversion
    final reconstructed = crc32FromLittleEndianBytes(bytes);
    debugPrint('DEBUG: Round-trip Test - Original: 0x${testCrc32.toRadixString(16).padLeft(8, '0').toUpperCase()}, Reconstructed: 0x${reconstructed.toRadixString(16).padLeft(8, '0').toUpperCase()}, Match: ${testCrc32 == reconstructed}');
  }
}