/// Non-web stand-in for the browser page bridge.
///
/// Every member throws: callers must guard with `kIsWeb`, and reaching this
/// on a native platform is a programming error, not a recoverable state.
class BrowserPage {
  BrowserPage._();

  static Future<bool> requestPersistentStorage() =>
      throw UnsupportedError('BrowserPage is only available on web');

  static void holdLeaveWarning() =>
      throw UnsupportedError('BrowserPage is only available on web');

  static void releaseLeaveWarning() =>
      throw UnsupportedError('BrowserPage is only available on web');
}
