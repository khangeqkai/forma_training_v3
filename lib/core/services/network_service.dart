import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../errors/failures.dart';
import '../utils/either.dart';
import 'logger_service.dart';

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
  Stream<bool> get connectivityStream => _connectivity.onConnectivityChanged
      .map((results) => results.any((result) => result != ConnectivityResult.none));
  
  /// Initialize network monitoring
  Future<void> initialize() async {
    LoggerService.info('NetworkService: Initializing network monitoring');
    
    // Check initial connectivity
    await _checkConnectivity();
    
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) async {
        final wasConnected = _isConnected;
        _isConnected = results.any((result) => result != ConnectivityResult.none);
        
        if (wasConnected != _isConnected) {
          LoggerService.info('NetworkService: Connectivity changed to: ${_isConnected ? 'connected' : 'disconnected'}');
        }
        
        // Perform additional check for actual internet connectivity
        if (_isConnected) {
          _isConnected = await _hasInternetAccess();
        }
      },
    );
  }
  
  /// Dispose network monitoring
  void dispose() {
    LoggerService.info('NetworkService: Disposing network monitoring');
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
      
      LoggerService.debug('NetworkService: Connectivity check result: $_isConnected');
      return _isConnected;
    } catch (e) {
      LoggerService.error('NetworkService: Error checking connectivity', e);
      _isConnected = false;
      return false;
    }
  }
  
  /// Check if device has actual internet access (not just connected to network)
  Future<bool> _hasInternetAccess() async {
    try {
      // Try to reach a reliable endpoint
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      LoggerService.debug('NetworkService: No internet access detected');
      return false;
    }
  }
  
  /// Execute network operation with connectivity check
  static Future<Either<Failure, T>> executeWithConnectivityCheck<T>(
    Future<T> Function() operation, {
    String? operationName,
  }) async {
    final networkService = NetworkService();
    
    LoggerService.info('NetworkService: Executing operation${operationName != null ? ' ($operationName)' : ''} with connectivity check');
    
    // Check connectivity first
    final isConnected = await networkService._checkConnectivity();
    if (!isConnected) {
      LoggerService.warning('NetworkService: No network connectivity detected');
      return const Left(NetworkFailure('No internet connection available', 'network_error'));
    }
    
    try {
      final result = await operation();
      LoggerService.info('NetworkService: Operation completed successfully${operationName != null ? ' ($operationName)' : ''}');
      return Right(result);
    } on SocketException catch (e, stackTrace) {
      LoggerService.error('NetworkService: Socket exception${operationName != null ? ' in $operationName' : ''}', e, stackTrace);
      return const Left(NetworkFailure('Network connection failed', 'network_error'));
    } on TimeoutException catch (e, stackTrace) {
      LoggerService.error('NetworkService: Timeout exception${operationName != null ? ' in $operationName' : ''}', e, stackTrace);
      return const Left(NetworkFailure('Request timed out', 'timeout'));
    } catch (e, stackTrace) {
      LoggerService.error('NetworkService: Unexpected error${operationName != null ? ' in $operationName' : ''}', e, stackTrace);
      return Left(NetworkFailure('Operation failed: ${e.toString()}', 'unknown'));
    }
  }
  
  /// Execute operation with timeout
  static Future<T> withTimeout<T>(
    Future<T> operation, {
    Duration timeout = const Duration(seconds: 30),
    String? operationName,
  }) async {
    LoggerService.info('NetworkService: Executing operation${operationName != null ? ' ($operationName)' : ''} with ${timeout.inSeconds}s timeout');
    
    try {
      final result = await operation.timeout(timeout);
      LoggerService.info('NetworkService: Operation completed within timeout${operationName != null ? ' ($operationName)' : ''}');
      return result;
    } on TimeoutException catch (e, stackTrace) {
      LoggerService.error('NetworkService: Operation timed out${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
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
    
    LoggerService.info('NetworkService: Starting operation${operationName != null ? ' ($operationName)' : ''} with retry (max: $maxRetries)');
    
    while (attempts < maxRetries) {
      attempts++;
      
      try {
        final result = await operation();
        if (attempts > 1) {
          LoggerService.info('NetworkService: Operation succeeded on attempt $attempts${operationName != null ? ' ($operationName)' : ''}');
        }
        return result;
      } catch (e, stackTrace) {
        LoggerService.warning('NetworkService: Attempt $attempts failed${operationName != null ? ' ($operationName)' : ''}: ${e.toString()}');
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          LoggerService.info('NetworkService: Error not retryable, giving up${operationName != null ? ' ($operationName)' : ''}');
          rethrow;
        }
        
        // If this was the last attempt, rethrow the error
        if (attempts >= maxRetries) {
          LoggerService.error('NetworkService: All retry attempts exhausted${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
          rethrow;
        }
        
        // Wait before retrying (exponential backoff)
        LoggerService.info('NetworkService: Retrying in ${delay.inSeconds}s${operationName != null ? ' ($operationName)' : ''}');
        await Future.delayed(delay);
        delay = Duration(milliseconds: (delay.inMilliseconds * backoffMultiplier).round());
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
    LoggerService.info('NetworkService: Executing robust operation${operationName != null ? ' ($operationName)' : ''}');
    
    try {
      if (checkConnectivity) {
        // First check connectivity
        final connectivityResult = await executeWithConnectivityCheck(() async => true, operationName: operationName);
        if (connectivityResult.isLeft) {
          return Left(connectivityResult.left);
        }
      }
      
      // Execute with timeout and retry
      final result = await withRetry(
        () => withTimeout(operation(), timeout: timeout, operationName: operationName),
        maxRetries: maxRetries,
        initialDelay: initialRetryDelay,
        operationName: operationName,
        shouldRetry: isNetworkRetryableError,
      );
      
      return Right(result);
    } on SocketException catch (e, stackTrace) {
      LoggerService.error('NetworkService: Socket exception in robust operation${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
      return const Left(NetworkFailure('Network connection failed', 'network_error'));
    } on TimeoutException catch (e, stackTrace) {
      LoggerService.error('NetworkService: Timeout in robust operation${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
      return const Left(NetworkFailure('Request timed out', 'timeout'));
    } catch (e, stackTrace) {
      LoggerService.error('NetworkService: Error in robust operation${operationName != null ? ' ($operationName)' : ''}', e, stackTrace);
      return Left(NetworkFailure('Operation failed: ${e.toString()}', 'unknown'));
    }
  }
}