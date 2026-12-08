import 'dart:typed_data';

/// A generated export, ready to hand to the platform.
class SessionExportFile {
  const SessionExportFile({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String fileName;
  final String mimeType;
  final Uint8List bytes;
}

/// One raw force reading, as recorded at 60 Hz.
class ForceSample {
  const ForceSample({
    required this.timeSeconds,
    required this.forceKg,
    required this.hand,
  });

  /// Seconds since the start of the recording it belongs to.
  final double timeSeconds;
  final double forceKg;

  /// 'left' or 'right'; null for readings below the noise floor, which are
  /// stored as zero without a hand.
  final String? hand;
}
