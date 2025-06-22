import 'dart:async';
import 'dart:math';
import '../services/logger_service.dart';

/// Retry helper utility for handling failed operations with various retry strategies
class RetryHelper {
  /// Execute operation with exponential backoff retry
  static Future<T> exponentialBackoff<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    Duration maxDelay = const Duration(minutes: 1),
    double backoffMultiplier = 2.0,
    double jitter = 0.1,
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempts = 0;
    Duration delay = initialDelay;
    final random = Random();
    
    LoggerService.info('RetryHelper: Starting exponential backoff retry${operationName != null ? ' for $operationName' : ''} (max: $maxRetries)');
    
    while (attempts < maxRetries) {
      attempts++;
      
      try {
        final result = await operation();
        if (attempts > 1) {
          LoggerService.info('RetryHelper: Operation succeeded on attempt $attempts${operationName != null ? ' ($operationName)' : ''}');
        }
        return result;
      } catch (e, stackTrace) {
        LoggerService.warning('RetryHelper: Attempt $attempts failed${operationName != null ? ' ($operationName)' : ''}: ${e.toString()}');
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          LoggerService.info('RetryHelper: Error not retryable, giving up${operationName != null ? ' ($operationName)' : ''}');
          rethrow;
        }
        
        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          LoggerService.error('RetryHelper: All retry attempts exhausted${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
          rethrow;
        }
        
        // Calculate delay with jitter
        final jitterAmount = delay.inMilliseconds * jitter;
        final jitterOffset = random.nextDouble() * jitterAmount * 2 - jitterAmount;
        final jitteredDelay = Duration(milliseconds: (delay.inMilliseconds + jitterOffset).round());
        
        // Ensure delay doesn't exceed maximum
        final actualDelay = jitteredDelay > maxDelay ? maxDelay : jitteredDelay;
        
        LoggerService.info('RetryHelper: Retrying in ${actualDelay.inSeconds}s${operationName != null ? ' ($operationName)' : ''}');
        await Future.delayed(actualDelay);
        
        // Calculate next delay (exponential backoff)
        delay = Duration(milliseconds: min(
          (delay.inMilliseconds * backoffMultiplier).round(),
          maxDelay.inMilliseconds,
        ));
      }
    }
    
    throw StateError('Retry logic failed unexpectedly');
  }
  
  /// Execute operation with linear backoff retry
  static Future<T> linearBackoff<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration delay = const Duration(seconds: 2),
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempts = 0;
    
    LoggerService.info('RetryHelper: Starting linear backoff retry${operationName != null ? ' for $operationName' : ''} (max: $maxRetries)');
    
    while (attempts < maxRetries) {
      attempts++;
      
      try {
        final result = await operation();
        if (attempts > 1) {
          LoggerService.info('RetryHelper: Operation succeeded on attempt $attempts${operationName != null ? ' ($operationName)' : ''}');
        }
        return result;
      } catch (e, stackTrace) {
        LoggerService.warning('RetryHelper: Attempt $attempts failed${operationName != null ? ' ($operationName)' : ''}: ${e.toString()}');
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          LoggerService.info('RetryHelper: Error not retryable, giving up${operationName != null ? ' ($operationName)' : ''}');
          rethrow;
        }
        
        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          LoggerService.error('RetryHelper: All retry attempts exhausted${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
          rethrow;
        }
        
        LoggerService.info('RetryHelper: Retrying in ${delay.inSeconds}s${operationName != null ? ' ($operationName)' : ''}');
        await Future.delayed(delay);
      }
    }
    
    throw StateError('Retry logic failed unexpectedly');
  }
  
  /// Execute operation with immediate retry (no delay)
  static Future<T> immediate<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempts = 0;
    
    LoggerService.info('RetryHelper: Starting immediate retry${operationName != null ? ' for $operationName' : ''} (max: $maxRetries)');
    
    while (attempts < maxRetries) {
      attempts++;
      
      try {
        final result = await operation();
        if (attempts > 1) {
          LoggerService.info('RetryHelper: Operation succeeded on attempt $attempts${operationName != null ? ' ($operationName)' : ''}');
        }
        return result;
      } catch (e, stackTrace) {
        LoggerService.warning('RetryHelper: Attempt $attempts failed${operationName != null ? ' ($operationName)' : ''}: ${e.toString()}');
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          LoggerService.info('RetryHelper: Error not retryable, giving up${operationName != null ? ' ($operationName)' : ''}');
          rethrow;
        }
        
        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          LoggerService.error('RetryHelper: All retry attempts exhausted${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
          rethrow;
        }
      }
    }
    
    throw StateError('Retry logic failed unexpectedly');
  }
  
  /// Execute operation with custom retry strategy
  static Future<T> custom<T>(
    Future<T> Function() operation, {
    required List<Duration> delays,
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    if (delays.isEmpty) {
      throw ArgumentError('Delays list cannot be empty');
    }
    
    int attempts = 0;
    final maxRetries = delays.length + 1; // +1 for initial attempt
    
    LoggerService.info('RetryHelper: Starting custom retry${operationName != null ? ' for $operationName' : ''} (max: $maxRetries)');
    
    while (attempts < maxRetries) {
      attempts++;
      
      try {
        final result = await operation();
        if (attempts > 1) {
          LoggerService.info('RetryHelper: Operation succeeded on attempt $attempts${operationName != null ? ' ($operationName)' : ''}');
        }
        return result;
      } catch (e, stackTrace) {
        LoggerService.warning('RetryHelper: Attempt $attempts failed${operationName != null ? ' ($operationName)' : ''}: ${e.toString()}');
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          LoggerService.info('RetryHelper: Error not retryable, giving up${operationName != null ? ' ($operationName)' : ''}');
          rethrow;
        }
        
        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          LoggerService.error('RetryHelper: All retry attempts exhausted${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
          rethrow;
        }
        
        // Get delay for this attempt (attempts is 1-indexed, delays is 0-indexed)
        final delay = delays[attempts - 1];
        LoggerService.info('RetryHelper: Retrying in ${delay.inSeconds}s${operationName != null ? ' ($operationName)' : ''}');
        await Future.delayed(delay);
      }
    }
    
    throw StateError('Retry logic failed unexpectedly');
  }
  
  /// Check if error is retryable based on common patterns
  static bool isRetryableError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    // Network-related errors
    if (errorString.contains('socket') ||
        errorString.contains('timeout') ||
        errorString.contains('connection') ||
        errorString.contains('network')) {
      return true;
    }
    
    // Server errors (5xx)
    if (errorString.contains('500') ||
        errorString.contains('502') ||
        errorString.contains('503') ||
        errorString.contains('504')) {
      return true;
    }
    
    // Rate limiting
    if (errorString.contains('429') ||
        errorString.contains('rate limit') ||
        errorString.contains('too many requests')) {
      return true;
    }
    
    // Temporary server issues
    if (errorString.contains('server error') ||
        errorString.contains('service unavailable') ||
        errorString.contains('temporarily unavailable')) {
      return true;
    }
    
    return false;
  }
  
  /// Check if error is a client error that should not be retried
  static bool isClientError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    // Client errors (4xx) - don't retry these
    if (errorString.contains('400') ||
        errorString.contains('401') ||
        errorString.contains('403') ||
        errorString.contains('404') ||
        errorString.contains('422')) {
      return true;
    }
    
    // Authentication/authorization errors
    if (errorString.contains('unauthorized') ||
        errorString.contains('forbidden') ||
        errorString.contains('invalid credentials') ||
        errorString.contains('access denied')) {
      return true;
    }
    
    // Validation errors
    if (errorString.contains('validation') ||
        errorString.contains('invalid format') ||
        errorString.contains('malformed')) {
      return true;
    }
    
    return false;
  }
  
  /// Get appropriate retry strategy based on operation type
  static RetryStrategy getStrategyForOperation(String operationType) {
    switch (operationType.toLowerCase()) {
      case 'auth':
      case 'authentication':
        return RetryStrategy.exponentialBackoff;
      case 'sync':
      case 'synchronization':
        return RetryStrategy.exponentialBackoff;
      case 'upload':
      case 'download':
        return RetryStrategy.exponentialBackoff;
      case 'device':
      case 'bluetooth':
        return RetryStrategy.linearBackoff;
      case 'quick':
      case 'immediate':
        return RetryStrategy.immediate;
      default:
        return RetryStrategy.exponentialBackoff;
    }
  }
  
  /// Execute operation with recommended strategy
  static Future<T> withRecommendedStrategy<T>(
    Future<T> Function() operation, {
    required String operationType,
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    final strategy = getStrategyForOperation(operationType);
    shouldRetry ??= (error) => isRetryableError(error) && !isClientError(error);
    
    switch (strategy) {
      case RetryStrategy.exponentialBackoff:
        return exponentialBackoff(
          operation,
          operationName: operationName,
          shouldRetry: shouldRetry,
        );
      case RetryStrategy.linearBackoff:
        return linearBackoff(
          operation,
          operationName: operationName,
          shouldRetry: shouldRetry,
        );
      case RetryStrategy.immediate:
        return immediate(
          operation,
          operationName: operationName,
          shouldRetry: shouldRetry,
        );
    }
  }
}

/// Retry strategy enumeration
enum RetryStrategy {
  exponentialBackoff,
  linearBackoff,
  immediate,
}