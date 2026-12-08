// Hands a generated file (a data export) to the user.
//
// Android/iOS: the system share sheet (save to Files/Drive, email, ...).
// Web: the browser share sheet on touch devices that can share files
// (phone browsers), otherwise a download (desktops).
import 'dart:typed_data';
import 'dart:ui';

import 'file_export_outcome.dart';

export 'file_export_outcome.dart';
export 'file_export_native.dart'
    if (dart.library.js_interop) 'file_export_web.dart';

/// The signature of [FileExport.deliver], so callers can take it as a
/// dependency (and tests can replace it).
typedef FileDeliverer = Future<FileExportOutcome> Function({
  required String fileName,
  required String mimeType,
  required Uint8List bytes,
  Rect? sharePositionOrigin,
});
