import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether [state] means the app has left the foreground, so a running
/// training session must pause.
///
/// In a browser `inactive` only means the window lost keyboard focus while
/// still fully visible (clicking another window on a laptop), so there only
/// a hidden page counts. Natively `inactive` precedes every backgrounding.
bool isAppBackgrounded(AppLifecycleState state) {
  if (kIsWeb) {
    return state == AppLifecycleState.hidden;
  }
  return state == AppLifecycleState.paused ||
      state == AppLifecycleState.inactive;
}
