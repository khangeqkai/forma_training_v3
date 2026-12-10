import 'dart:async';

class BleOperationExecutor {
  /// Execute an operation with a timeout
  Future<T> executeWithTimeout<T>(
    Future<T> Function() operation,
    Duration timeout,
    String timeoutMessage,
  ) async {
    try {
      return await operation().timeout(
        timeout,
        onTimeout: () {
          throw TimeoutException(timeoutMessage, timeout);
        },
      );
    } on TimeoutException {
      rethrow;
    } catch (error) {
      rethrow;
    }
  }

  /// Execute a refresh operation with timeout
  Future<T> executeRefreshOperation<T>(
      String operationName, Future<T> Function() operation,
      {Duration? timeout}) async {
    try {
      return await executeWithTimeout(
        operation,
        timeout ?? const Duration(seconds: 10),
        '$operationName timed out',
      );
    } catch (error) {
      rethrow;
    }
  }
}
