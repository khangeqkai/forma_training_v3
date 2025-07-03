import 'package:logger/logger.dart';
import 'dart:math' as math;

class LoggerService {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      noBoxingByDefault: true,
    ),
  );
  
  static String? _currentCorrelationId;
  static final Map<String, String> _sessionContext = {};
  
  // Traditional logging methods (maintained for backward compatibility)
  static void debug(String message) => _logger.d(_formatMessage(message));
  static void info(String message) => _logger.i(_formatMessage(message));
  static void warning(String message) => _logger.w(_formatMessage(message));
  static void error(String message, [dynamic error, StackTrace? stackTrace]) => 
    _logger.e(_formatMessage(message), error: error, stackTrace: stackTrace);
  
  // Action-based logging methods
  static void logAction({
    required String action,
    String? feature,
    Map<String, dynamic>? context,
    String? result,
    Map<String, dynamic>? metadata,
    String? correlationId,
  }) {
    final actionData = _buildActionLog(
      action: action,
      feature: feature,
      context: context,
      result: result,
      metadata: metadata,
      correlationId: correlationId,
    );
    _logger.i(_formatStructuredMessage('ACTION', actionData));
  }
  
  static void logUserAction({
    required String action,
    String? feature,
    Map<String, dynamic>? context,
    String? correlationId,
  }) {
    logAction(
      action: action,
      feature: feature,
      context: context,
      result: 'triggered',
      metadata: {'type': 'user_action'},
      correlationId: correlationId,
    );
  }
  
  static void logSystemAction({
    required String action,
    required String feature,
    Map<String, dynamic>? context,
    String? result,
    Duration? duration,
    String? correlationId,
  }) {
    final metadata = <String, dynamic>{'type': 'system_action'};
    if (duration != null) {
      metadata['duration_ms'] = duration.inMilliseconds;
    }
    
    logAction(
      action: action,
      feature: feature,
      context: context,
      result: result,
      metadata: metadata,
      correlationId: correlationId,
    );
  }
  
  static void logBusinessEvent({
    required String event,
    required String feature,
    Map<String, dynamic>? context,
    String? result,
    String? correlationId,
  }) {
    logAction(
      action: event,
      feature: feature,
      context: context,
      result: result,
      metadata: {'type': 'business_event'},
      correlationId: correlationId,
    );
  }
  
  static void logError({
    required String action,
    required String feature,
    required String errorMessage,
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
    String? correlationId,
  }) {
    final errorData = _buildActionLog(
      action: action,
      feature: feature,
      context: context,
      result: 'error',
      metadata: {
        'type': 'error',
        'error_message': errorMessage,
        if (error != null) 'error_details': error.toString(),
      },
      correlationId: correlationId,
    );
    _logger.e(_formatStructuredMessage('ERROR', errorData), error: error, stackTrace: stackTrace);
  }
  
  // Correlation ID management
  static String generateCorrelationId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = math.Random().nextInt(9999).toString().padLeft(4, '0');
    return 'CID_${timestamp}_$random';
  }
  
  static void setCorrelationId(String correlationId) {
    _currentCorrelationId = correlationId;
  }
  
  static String? getCorrelationId() => _currentCorrelationId;
  
  static void clearCorrelationId() {
    _currentCorrelationId = null;
  }
  
  // Session context management
  static void setSessionContext(String key, String value) {
    _sessionContext[key] = value;
  }
  
  static void removeSessionContext(String key) {
    _sessionContext.remove(key);
  }
  
  static void clearSessionContext() {
    _sessionContext.clear();
  }
  
  // Performance tracking
  static Stopwatch startPerformanceTracking(String action, {String? feature}) {
    final stopwatch = Stopwatch()..start();
    debug('PERF_START: $action${feature != null ? ' [$feature]' : ''}');
    return stopwatch;
  }
  
  static void endPerformanceTracking(
    Stopwatch stopwatch,
    String action, {
    String? feature,
    String? result,
    Map<String, dynamic>? context,
  }) {
    stopwatch.stop();
    logSystemAction(
      action: action,
      feature: feature ?? 'unknown',
      context: context,
      result: result ?? 'completed',
      duration: stopwatch.elapsed,
    );
  }
  
  // Private helper methods
  static String _formatMessage(String message) {
    final correlationId = _currentCorrelationId;
    final contextInfo = _sessionContext.isNotEmpty ? ' ${_sessionContext.toString()}' : '';
    return correlationId != null 
        ? '[$correlationId] $message$contextInfo'
        : '$message$contextInfo';
  }
  
  static Map<String, dynamic> _buildActionLog({
    required String action,
    String? feature,
    Map<String, dynamic>? context,
    String? result,
    Map<String, dynamic>? metadata,
    String? correlationId,
  }) {
    final log = <String, dynamic>{
      'action': action,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (feature != null) log['feature'] = feature;
    if (result != null) log['result'] = result;
    if (correlationId != null || _currentCorrelationId != null) {
      log['correlation_id'] = correlationId ?? _currentCorrelationId;
    }
    if (_sessionContext.isNotEmpty) log['session_context'] = Map.from(_sessionContext);
    if (context != null && context.isNotEmpty) log['context'] = context;
    if (metadata != null && metadata.isNotEmpty) log['metadata'] = metadata;
    
    return log;
  }
  
  static String _formatStructuredMessage(String level, Map<String, dynamic> data) {
    final actionInfo = '${data['action']}${data['feature'] != null ? ' [${data['feature']}]' : ''}';
    final result = data['result'] != null ? ' -> ${data['result']}' : '';
    final duration = data['metadata']?['duration_ms'] != null ? ' (${data['metadata']['duration_ms']}ms)' : '';
    
    return '$level: $actionInfo$result$duration ${data.toString()}';
  }
}