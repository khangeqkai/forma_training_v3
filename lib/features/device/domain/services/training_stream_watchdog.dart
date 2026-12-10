/// What the latest [TrainingStreamWatchdog.check] found.
enum TrainingStreamCheck {
  /// Packets are arriving.
  live,

  /// No packet for [TrainingStreamWatchdog.staleAfter]: the reading on screen
  /// is out of date, so nothing may be counted from it.
  stale,

  /// No packet for [TrainingStreamWatchdog.silenceLimit]: the stream is dead.
  silent,
}

/// Notices when a running training stream stops delivering packets.
///
/// The device sends 60 packets a second while training mode is on, so a gap
/// of [staleAfter] means the reading is out of date, and a gap of
/// [silenceLimit] means the stream is dead even if no disconnect was
/// reported. Browsers (Bluefy on iPhone in particular) can stop delivering
/// notifications without ever firing a disconnect.
///
/// The owner calls [check] every [checkInterval]. A check that arrives much
/// later than the one before means the app itself was frozen (a locked phone
/// suspends the browser), so that time is not counted against the device.
class TrainingStreamWatchdog {
  /// Gap after which the reading on screen is out of date.
  static const Duration staleAfter = Duration(milliseconds: 500);

  /// Longest gap between packets before the stream counts as lost.
  static const Duration silenceLimit = Duration(seconds: 3);

  /// How often the owner should call [check].
  static const Duration checkInterval = Duration(milliseconds: 250);

  /// A gap between checks longer than this means the app was frozen.
  static const Duration frozenGap = Duration(seconds: 2);

  DateTime? _lastPacket;
  DateTime? _lastCheck;

  /// Whether a stream is being watched.
  bool get isWatching => _lastPacket != null;

  /// Start (or restart) watching a stream that was just started at [now].
  void watch(DateTime now) {
    _lastPacket = now;
    _lastCheck = now;
  }

  /// Stop watching; [check] reports [TrainingStreamCheck.live] until [watch]
  /// is called again.
  void stop() {
    _lastPacket = null;
    _lastCheck = null;
  }

  /// Record a packet received at [now].
  void packetArrived(DateTime now) {
    if (isWatching) _lastPacket = now;
  }

  /// How the watched stream stands at [now].
  TrainingStreamCheck check(DateTime now) {
    final lastPacket = _lastPacket;
    final lastCheck = _lastCheck;
    if (lastPacket == null || lastCheck == null) {
      return TrainingStreamCheck.live;
    }

    _lastCheck = now;

    if (now.difference(lastCheck) > frozenGap) {
      // The app was not running; give the device a fresh window.
      _lastPacket = now;
      return TrainingStreamCheck.live;
    }

    final gap = now.difference(lastPacket);
    if (gap > silenceLimit) return TrainingStreamCheck.silent;
    if (gap > staleAfter) return TrainingStreamCheck.stale;
    return TrainingStreamCheck.live;
  }
}
