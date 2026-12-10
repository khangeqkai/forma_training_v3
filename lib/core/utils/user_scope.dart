/// For keepAlive notifiers holding one user's data, which rebuild when the
/// user changes (they watch `currentUserIdProvider`). A rebuild keeps the
/// notifier, so work started for the previous user could still write into
/// the new user's state; that work checks [isCurrent] after each await.
class UserScope {
  int _generation = 0;

  /// Call from `build`: work started before is now stale.
  void reset() => _generation++;

  /// Taken when work starts.
  int get token => _generation;

  /// Whether the user is still the one [token] was taken for.
  bool isCurrent(int token) => token == _generation;
}
