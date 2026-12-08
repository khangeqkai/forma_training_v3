import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import 'file_export_outcome.dart';

/// Native (Android/iOS) file export through the system share sheet.
class FileExport {
  FileExport._();

  /// Opens the share sheet with [bytes] as a file named [fileName].
  ///
  /// [sharePositionOrigin] anchors the popover on iPad; other platforms
  /// ignore it.
  static Future<FileExportOutcome> deliver({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    Rect? sharePositionOrigin,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType)],
        // XFile.fromData ignores its name on most platforms.
        fileNameOverrides: [fileName],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );

    return switch (result.status) {
      ShareResultStatus.success => FileExportOutcome.shared,
      ShareResultStatus.dismissed => FileExportOutcome.dismissed,
      ShareResultStatus.unavailable => FileExportOutcome.handedOff,
    };
  }
}
