/// Lets the caller stop an export build it no longer needs (the user moved
/// to another session). The build checks it at every point where it pauses
/// for the UI, so a superseded build stops instead of competing with the
/// one that is wanted (in a browser they all share one thread).
class ExportCancellation {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;

  /// Throws [ExportCancelledException] once [cancel] has been called.
  void check() {
    if (_cancelled) throw const ExportCancelledException();
  }
}

/// Thrown by a build stopped through [ExportCancellation.cancel].
class ExportCancelledException implements Exception {
  const ExportCancelledException();

  @override
  String toString() => 'Export build cancelled';
}
