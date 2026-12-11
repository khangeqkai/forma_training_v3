/// Seconds at the end of a rest that count down to the next hold.
const int restFinalCountSeconds = 3;

/// Whether a rest is in its final count: its last [restFinalCountSeconds]
/// seconds. A rest no longer than the count never is, so a short rest still
/// looks like a rest. [restSeconds] is null when no rest is running.
bool isRestFinalCount({
  required int? restSeconds,
  required int remainingSeconds,
}) {
  if (restSeconds == null || restSeconds <= restFinalCountSeconds) {
    return false;
  }
  return remainingSeconds > 0 && remainingSeconds <= restFinalCountSeconds;
}
