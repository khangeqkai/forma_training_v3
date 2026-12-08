import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';
import 'dart:ui';

import 'file_export_outcome.dart';

@JS('navigator')
external JSObject get _navigator;

@JS('document')
external JSObject get _document;

@JS('window')
external JSObject get _window;

@JS('URL.createObjectURL')
external JSString _createObjectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

extension type _FilePropertyBag._(JSObject _) implements JSObject {
  external factory _FilePropertyBag({String type});
}

@JS('File')
extension type _JSFile._(JSObject _) implements JSObject {
  external factory _JSFile(
    JSArray<JSAny> parts,
    String name,
    _FilePropertyBag options,
  );
}

/// Browser file export.
///
/// Touch devices whose browser can share files (Web Share API level 2) open
/// the share sheet, so the file can go to Files, Drive, mail... Everything
/// else, desktops included, downloads it. The choice is made up front from
/// the device and what the browser supports: a share that fails is reported
/// as an error, never turned into a download.
class FileExport {
  FileExport._();

  static Future<FileExportOutcome> deliver({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    Rect? sharePositionOrigin,
  }) async {
    final file = _JSFile(
      [bytes.toJS].toJS,
      fileName,
      _FilePropertyBag(type: mimeType),
    );

    if (_isTouchDevice() && _canShareFiles(file)) {
      return _share(file);
    }
    _download(file, fileName);
    return FileExportOutcome.downloaded;
  }

  /// Phones and tablets (a finger is the main pointer). Desktop browsers
  /// can often share files too, but their share dialogs (Windows, macOS)
  /// may offer no way to save the file, so desktops always download.
  static bool _isTouchDevice() => _window
      .callMethod<JSObject>('matchMedia'.toJS, '(pointer: coarse)'.toJS)
      .getProperty<JSBoolean>('matches'.toJS)
      .toDart;

  static JSObject _shareData(JSObject file) =>
      JSObject()..setProperty('files'.toJS, [file].toJS);

  static bool _canShareFiles(JSObject file) {
    if (!_navigator.has('share') || !_navigator.has('canShare')) return false;
    return _navigator
        .callMethod<JSBoolean>('canShare'.toJS, _shareData(file))
        .toDart;
  }

  static Future<FileExportOutcome> _share(JSObject file) async {
    final promise =
        _navigator.callMethod<JSObject>('share'.toJS, _shareData(file));

    // Settle on null for success and on a wrapper holding the rejection
    // reason otherwise: the reason itself may be anything, even undefined,
    // and reading it this way works the same under dart2js and wasm.
    final settled = promise.callMethod<JSPromise<JSObject?>>(
      'then'.toJS,
      ((JSAny? _) => null).toJS,
      ((JSAny? reason) => JSObject()..setProperty('reason'.toJS, reason)).toJS,
    );
    final rejection = await settled.toDart;
    if (rejection == null) return FileExportOutcome.shared;

    final reason = rejection.getProperty<JSAny?>('reason'.toJS);
    final String? name;
    final String detail;
    if (reason != null && reason.isA<JSObject>()) {
      final error = reason as JSObject;
      name = error.getProperty<JSAny?>('name'.toJS)?.dartify()?.toString();
      detail =
          error.getProperty<JSAny?>('message'.toJS)?.dartify()?.toString() ??
              'no details';
    } else {
      name = null;
      detail = reason?.dartify()?.toString() ?? 'no details';
    }

    if (name == 'AbortError') return FileExportOutcome.dismissed;
    if (name == 'NotAllowedError') {
      throw StateError(
        'The browser blocked the share sheet. Tap export again to share.',
      );
    }
    throw StateError('The browser could not share the file ($detail).');
  }

  static void _download(JSObject file, String fileName) {
    final url = _createObjectUrl(file);
    final anchor =
        _document.callMethod<JSObject>('createElement'.toJS, 'a'.toJS)
          ..setProperty('href'.toJS, url)
          ..setProperty('download'.toJS, fileName.toJS);
    final body = _document.getProperty<JSObject>('body'.toJS);
    body.callMethod<JSAny?>('appendChild'.toJS, anchor);
    anchor.callMethod<JSAny?>('click'.toJS);
    anchor.callMethod<JSAny?>('remove'.toJS);
    // The click starts the download synchronously; give the browser a moment
    // to read the blob before releasing it.
    Future<void>.delayed(const Duration(seconds: 30), () {
      _revokeObjectUrl(url);
    });
  }
}
