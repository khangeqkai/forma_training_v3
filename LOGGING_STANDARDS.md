# Logging Standards and Guidelines

## Overview

This document defines the logging standards for the Forma Training application, implementing an **action-based logging strategy** that focuses on meaningful events and user journeys rather than verbose debugging output.

## Core Principles

### 🎯 Action-Based Logging Philosophy

**Log Actions, Not States**
- Focus on what happens (user clicks, API calls, errors) rather than intermediate state changes
- Every log entry should answer: "What action occurred?" and "What was the outcome?"

**Meaningful Context**
- Include enough context to understand and reproduce issues
- Use correlation IDs to track user journeys across features
- Provide actionable information for debugging

**Performance Conscious**
- Minimize logging overhead in production
- Use appropriate log levels to control verbosity
- Avoid logging in hot code paths unless necessary

## Enhanced LoggerService API

### Core Methods

#### Traditional Logging (Backward Compatibility)
```dart
import '../core/services/logger_service.dart';

// Basic logging with automatic correlation ID and context
LoggerService.debug('Debug information');
LoggerService.info('General information');
LoggerService.warning('Warning message');
LoggerService.error('Error message', error, stackTrace);
```

#### Action-Based Logging Methods

##### 1. User Actions
Track user interactions and decisions:
```dart
LoggerService.logUserAction(
  action: 'login_button_pressed',
  feature: 'auth',
  context: {'email': 'user@***', 'method': 'otp'},
);

LoggerService.logUserAction(
  action: 'device_connect_initiated',
  feature: 'device',
  context: {'device_name': 'FormaOne_123', 'signal_strength': -45},
);
```

##### 2. System Actions
Track system operations and API calls:
```dart
final stopwatch = LoggerService.startPerformanceTracking('api_call', feature: 'auth');

// ... perform operation ...

LoggerService.endPerformanceTracking(
  stopwatch,
  'send_otp',
  feature: 'auth',
  result: 'success',
  context: {'email': 'user@***'},
);

// Or manually log system actions
LoggerService.logSystemAction(
  action: 'database_sync',
  feature: 'profile',
  context: {'records_synced': 15},
  result: 'success',
  duration: Duration(milliseconds: 350),
);
```

##### 3. Business Events
Track important business logic events:
```dart
LoggerService.logBusinessEvent(
  event: 'profile_created',
  feature: 'profile',
  context: {
    'user_id': userId,
    'climbing_grade': 'V4',
    'units': 'metric'
  },
  result: 'success',
);

LoggerService.logBusinessEvent(
  event: 'training_session_completed',
  feature: 'train',
  context: {
    'duration_minutes': 45,
    'exercises_completed': 12,
    'device_connected': true
  },
);
```

##### 4. Error Logging
Comprehensive error tracking with context:
```dart
LoggerService.logError(
  action: 'device_connection',
  feature: 'device',
  errorMessage: 'Failed to connect to BLE device',
  error: exception,
  stackTrace: stackTrace,
  context: {
    'device_id': deviceId,
    'retry_count': 3,
    'signal_strength': -65,
    'permissions_granted': true
  },
);
```

### Correlation ID Management

Track user journeys across features:
```dart
// Generate and set correlation ID for user session
final correlationId = LoggerService.generateCorrelationId();
LoggerService.setCorrelationId(correlationId);

// All subsequent logs will include this correlation ID
LoggerService.logUserAction(action: 'login_started', feature: 'auth');
LoggerService.logSystemAction(action: 'otp_sent', feature: 'auth', result: 'success');

// Clear when user session ends
LoggerService.clearCorrelationId();
```

### Session Context

Maintain persistent context throughout user session:
```dart
// Set session context
LoggerService.setSessionContext('user_id', userId);
LoggerService.setSessionContext('device_type', 'iOS');
LoggerService.setSessionContext('app_version', '1.2.3');

// All logs will include this context automatically
LoggerService.logUserAction(action: 'profile_edit', feature: 'profile');
// Output includes: {user_id: '123', device_type: 'iOS', app_version: '1.2.3'}
```

## Feature-Specific Logging Patterns

### Authentication Feature
```dart
// User starts login
final correlationId = LoggerService.generateCorrelationId();
LoggerService.setCorrelationId(correlationId);

LoggerService.logUserAction(
  action: 'login_started',
  feature: 'auth',
  context: {'email': sanitizeEmail(email)},
);

// OTP sent
LoggerService.logSystemAction(
  action: 'otp_sent',
  feature: 'auth',
  result: 'success',
  context: {'email': sanitizeEmail(email)},
);

// Login completed
LoggerService.logBusinessEvent(
  event: 'user_authenticated',
  feature: 'auth',
  result: 'success',
  context: {'method': 'otp', 'new_user': false},
);
```

### Device/BLE Feature
```dart
// Device scanning
LoggerService.logUserAction(
  action: 'device_scan_started',
  feature: 'device',
);

// Device found
LoggerService.logSystemAction(
  action: 'device_discovered',
  feature: 'device',
  result: 'success',
  context: {
    'device_name': device.name,
    'signal_strength': device.rssi,
    'is_connectable': device.connectable,
  },
);

// Connection attempt
final stopwatch = LoggerService.startPerformanceTracking('device_connection', feature: 'device');

try {
  await device.connect();
  
  LoggerService.endPerformanceTracking(
    stopwatch,
    'device_connection',
    feature: 'device',
    result: 'success',
    context: {'device_name': device.name},
  );
  
  LoggerService.logBusinessEvent(
    event: 'device_connected',
    feature: 'device',
    result: 'success',
    context: {'device_name': device.name},
  );
} catch (e) {
  LoggerService.logError(
    action: 'device_connection',
    feature: 'device',
    errorMessage: 'Failed to connect to device',
    error: e,
    context: {'device_name': device.name, 'retry_count': retryCount},
  );
}
```

### Profile Feature
```dart
// Profile creation
LoggerService.logUserAction(
  action: 'profile_creation_started',
  feature: 'profile',
);

// Profile data validation
LoggerService.logSystemAction(
  action: 'profile_validation',
  feature: 'profile',
  result: validationResult ? 'success' : 'failed',
  context: {
    'fields_validated': ['name', 'age', 'climbing_grade'],
    'validation_errors': validationErrors,
  },
);

// Profile saved
LoggerService.logBusinessEvent(
  event: 'profile_created',
  feature: 'profile',
  result: 'success',
  context: {
    'climbing_grade': profile.climbingGrade,
    'units': profile.units,
    'onboarding_completed': true,
  },
);
```

## Log Levels and Usage

### ERROR Level
- **When**: Exceptions, failures that affect user experience
- **Include**: Full context, stack traces, recovery actions
```dart
LoggerService.logError(
  action: 'api_call',
  feature: 'auth',
  errorMessage: 'Authentication API call failed',
  error: exception,
  stackTrace: stackTrace,
  context: {'endpoint': '/auth/verify', 'retry_count': 2},
);
```

### WARNING Level
- **When**: Recoverable issues, performance concerns, deprecated usage
- **Use**: Traditional `LoggerService.warning()` method
```dart
LoggerService.warning('Device connection unstable, signal strength: $rssi');
```

### INFO Level
- **When**: Important business actions, system actions, user actions
- **Use**: Action-based logging methods
```dart
LoggerService.logBusinessEvent(
  event: 'training_session_started',
  feature: 'train',
  context: {'session_type': 'strength', 'planned_duration': 60},
);
```

### DEBUG Level
- **When**: Development debugging only
- **Include**: Minimal context, avoid in production
```dart
LoggerService.debug('BLE characteristic discovered: ${characteristic.uuid}');
```

## Anti-Patterns to Avoid

### ❌ Don't Log State Changes
```dart
// BAD: Logging every state update
LoggerService.info('Device state changed to: $state');
LoggerService.info('Loading state: $isLoading');
```

### ❌ Don't Log Repetitive Operations
```dart
// BAD: Logging every poll/timer iteration
LoggerService.info('Polling device status...');
LoggerService.info('Timer tick: $currentTime');
```

### ❌ Don't Use print() Statements
```dart
// BAD: Using print instead of LoggerService
print('Debug info: $data');
debugPrint('Widget rebuilt');
```

### ❌ Don't Log Sensitive Information
```dart
// BAD: Logging sensitive data
LoggerService.info('User password: $password');
LoggerService.info('Auth token: $token');

// GOOD: Sanitize or mask sensitive data
LoggerService.info('User email: ${sanitizeEmail(email)}');
LoggerService.info('Auth token: ${token.substring(0, 8)}...');
```

## Best Practices

### ✅ Use Correlation IDs for User Journeys
```dart
// Start of user flow
final correlationId = LoggerService.generateCorrelationId();
LoggerService.setCorrelationId(correlationId);

// All related actions will be linked
LoggerService.logUserAction(action: 'onboarding_started', feature: 'profile');
LoggerService.logSystemAction(action: 'profile_validation', feature: 'profile', result: 'success');
LoggerService.logBusinessEvent(event: 'onboarding_completed', feature: 'profile');
```

### ✅ Include Performance Context
```dart
final stopwatch = LoggerService.startPerformanceTracking('database_sync', feature: 'data');
// ... operation ...
LoggerService.endPerformanceTracking(
  stopwatch,
  'database_sync',
  feature: 'data',
  result: 'success',
  context: {'records_synced': recordCount},
);
```

### ✅ Provide Actionable Error Context
```dart
LoggerService.logError(
  action: 'file_upload',
  feature: 'attachments',
  errorMessage: 'File upload failed due to network timeout',
  error: exception,
  context: {
    'file_size_bytes': fileSize,
    'upload_progress': '75%',
    'network_type': 'wifi',
    'retry_recommended': true,
  },
);
```

### ✅ Use Feature Names Consistently
- `auth` - Authentication and authorization
- `device` - BLE device management
- `profile` - User profile and onboarding
- `home` - Dashboard and navigation
- `train` - Training sessions and workouts
- `history` - Training history and analytics
- `schedule` - Training scheduling
- `social` - Social features and sharing
- `data` - Data synchronization and storage

## Migration Guidelines

### Phase 1: Update Existing Logs
1. Replace `print()` and `debugPrint()` with `LoggerService.debug()`
2. Add correlation IDs to user flow entry points
3. Convert error logs to use `LoggerService.logError()`

### Phase 2: Implement Action-Based Logging
1. Identify key user actions per feature
2. Add `logUserAction()` calls for user interactions
3. Add `logSystemAction()` calls for API/database operations
4. Add `logBusinessEvent()` calls for important business logic

### Phase 3: Optimize and Monitor
1. Remove verbose debug logging
2. Add performance tracking for critical operations
3. Monitor log volume and adjust levels as needed
4. Gather feedback from debugging sessions

## Debugging Workflows

### Finding User Journey Issues
1. Search logs by correlation ID: `grep "CID_1234567890_1234" logs/`
2. Filter by feature: Look for `[feature_name]` in log output
3. Track action sequences: Follow `action:` entries chronologically

### Performance Investigation
1. Look for `duration_ms` in log metadata
2. Search for `PERF_START` and corresponding action completions
3. Compare duration patterns across similar operations

### Error Analysis
1. Search for `ERROR:` level logs
2. Review `error_message` and `context` fields
3. Check correlation ID for related user actions
4. Look for retry patterns and recovery attempts

This action-based logging strategy will dramatically improve debugging efficiency and provide clear visibility into user journeys and system behavior.