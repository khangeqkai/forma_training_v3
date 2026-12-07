import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../platform/browser_page.dart';

/// While a page using this mixin is on screen, the browser asks for
/// confirmation before a reload or tab close, which would otherwise discard
/// the training session in progress. Does nothing on native platforms.
///
/// Browser back is handled separately by each page's `PopScope`.
mixin BrowserLeaveGuard<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    if (kIsWeb) BrowserPage.holdLeaveWarning();
  }

  @override
  void dispose() {
    if (kIsWeb) BrowserPage.releaseLeaveWarning();
    super.dispose();
  }
}
