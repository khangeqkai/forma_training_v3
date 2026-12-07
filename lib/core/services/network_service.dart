import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../errors/failures.dart';
import '../utils/either.dart';

/// Network service for handling connectivity checks and network-related operations
class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  /// Current connectivity status
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  /// Stream of connectivity changes
  Stream<bool> get connectivityStream =>
      _connectivity.onConnectivityChanged.map((results) =>
          results.any((result) => result != ConnectivityResult.none));

  /// Initialize network monitoring
  Future<void> initialize() async {
    // Check initial connectivity
    await _checkConnectivity();

    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) async {
        _isConnected =
            results.any((result) => result != ConnectivityResult.none);

        // Perform additional check for actual internet connectivity
        if (_isConnected) {
          _isConnected = await _hasInternetAccess();
        }
      },
    );
  }

  /// Dispose network monitoring
  void dispose() {
    _connectivitySubscription?.cancel();
  }

  /// Check current connectivity status
  Future<bool> _checkConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _isConnected = results.any((result) => result != ConnectivityResult.none);

      // If we have connectivity, check for actual internet access
      if (_isConnected) {
        _isConnected = await _hasInternetAccess();
      }

      return _isConnected;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  /// Check if device has actual internet access (not just connected to network)
  Future<bool> _hasInternetAccess() async {
    // Browsers cannot do DNS lookups. The browser's own online state (already
    // reported through connectivity_plus by the caller) is the only signal.
    if (kIsWeb) {
      return true;
    }

    try {
      // Try to reach a reliable endpoint
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Execute network operation with connectivity check
  static Future<Either<Failure, T>> executeWithConnectivityCheck<T>(
    Future<T> Function() operation, {
    String? operationName,
  }) async {
    final networkService = NetworkService();

    // Check connectivity first
    final isConnected = await networkService._checkConnectivity();
    if (!isConnected) {
      return const Left(
          NetworkFailure('No internet connection available', 'network_error'));
    }

    try {
      final result = await operation();
      return Right(result);
    } on SocketException catch (_) {
      return const Left(
          NetworkFailure('Network connection failed', 'network_error'));
    } on TimeoutException catch (_) {
      return const Left(NetworkFailure('Request timed out', 'timeout'));
    } catch (e) {
      return Left(
          NetworkFailure('Operation failed: ${e.toString()}', 'unknown'));
    }
  }

  /// Execute operation with timeout
  static Future<T> withTimeout<T>(
    Future<T> operation, {
    Duration timeout = const Duration(seconds: 30),
    String? operationName,
  }) async {
    try {
      final result = await operation.timeout(timeout);
      return result;
    } on TimeoutException catch (_) {
      rethrow;
    }
  }

  /// Execute operation with retry logic
  static Future<T> withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempts = 0;
    Duration delay = initialDelay;

    while (attempts < maxRetries) {
      attempts++;

      try {
        final result = await operation();
        return result;
      } catch (e) {
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          rethrow;
        }

        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          rethrow;
        }

        // Wait before retrying (exponential backoff)
        await Future.delayed(delay);
        delay = Duration(
            milliseconds: (delay.inMilliseconds * backoffMultiplier).round());
      }
    }

    throw StateError('Retry logic failed unexpectedly');
  }

  /// Check if error is network-related and retryable
  static bool isNetworkRetryableError(dynamic error) {
    if (error is SocketException) return true;
    if (error is TimeoutException) return true;
    if (error is HttpException) {
      // Retry on server errors but not client errors
      return error.message.contains('500') ||
          error.message.contains('502') ||
          error.message.contains('503') ||
          error.message.contains('504');
    }
    return false;
  }

  /// Execute network operation with full error handling, timeout, and retry
  static Future<Either<Failure, T>> executeRobust<T>(
    Future<T> Function() operation, {
    String? operationName,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
    Duration initialRetryDelay = const Duration(seconds: 1),
    bool checkConnectivity = true,
  }) async {
    try {
      if (checkConnectivity) {
        // First check connectivity
        final connectivityResult = await executeWithConnectivityCheck(
            () async => true,
            operationName: operationName);
        if (connectivityResult.isLeft) {
          return Left(connectivityResult.left);
        }
      }

      // Execute with timeout and retry
      final result = await withRetry(
        () => withTimeout(operation(),
            timeout: timeout, operationName: operationName),
        maxRetries: maxRetries,
        initialDelay: initialRetryDelay,
        operationName: operationName,
        shouldRetry: isNetworkRetryableError,
      );

      return Right(result);
    } on SocketException catch (_) {
      return const Left(
          NetworkFailure('Network connection failed', 'network_error'));
    } on TimeoutException catch (_) {
      return const Left(NetworkFailure('Request timed out', 'timeout'));
    } catch (e) {
      return Left(
          NetworkFailure('Operation failed: ${e.toString()}', 'unknown'));
    }
  }
}
