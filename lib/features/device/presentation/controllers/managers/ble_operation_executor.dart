import 'dart:async';
import '../../../../../core/services/logger_service.dart';
import '../../../core/ble_constants.dart';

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
    } on TimeoutException catch (e) {
      LoggerService.error('BleOperationExecutor: Operation timed out: ${e.message}');
      rethrow;
    } catch (error) {
      LoggerService.error('BleOperationExecutor: Operation failed: $error');
      rethrow;
    }
  }

  /// Enhanced error boundary for connection operations
  Future<void> executeConnectionOperation(
    String operationName,
    Future<void> Function() operation,
    {
      Duration? timeout,
      required Function(String) onError,
    }
  ) async {
    final operationTimeout = timeout ?? BleConstants.connectionTimeout;
    
    try {
      LoggerService.info('BleOperationExecutor: Starting $operationName with ${operationTimeout.inSeconds}s timeout');
      
      await executeWithTimeout(
        operation,
        operationTimeout,
        '$operationName timed out after ${operationTimeout.inSeconds} seconds',
      );
      
      LoggerService.info('BleOperationExecutor: $operationName completed successfully');
    } on TimeoutException catch (e) {
      LoggerService.error('BleOperationExecutor: $operationName timed out: ${e.message}');
      onError('Connection timed out. Please try again.');
    } catch (error) {
      LoggerService.error('BleOperationExecutor: $operationName failed: $error');
      onError(error.toString());
    }
  }

  /// Execute a refresh operation with timeout
  Future<T> executeRefreshOperation<T>(
    String operationName,
    Future<T> Function() operation,
    {Duration? timeout}
  ) async {
    try {
      return await executeWithTimeout(
        operation,
        timeout ?? const Duration(seconds: 10),
        '$operationName timed out',
      );
    } catch (error) {
      LoggerService.error('BleOperationExecutor: $operationName failed: $error');
      rethrow;
    }
  }
}