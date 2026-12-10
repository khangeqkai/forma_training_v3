/// Runs asynchronous operations one after the other, in the order asked.
///
/// A failed operation reports its error to its own caller and does not stop
/// the ones behind it.
class SerialTaskQueue {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
