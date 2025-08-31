import '../entities/max_pull_session_entity.dart';
import '../entities/endurance_profile_entity.dart';

/// Service to validate if a device has sufficient data for specific hand configurations
class DeviceHandValidationService {
  static const double minValidPullValue = 3.0; // 3kg minimum threshold
  
  /// Check if device has valid data for the specified target hands configuration
  bool hasValidDataForTargetHands({
    required List<MaxPullSessionEntity> deviceSessions,
    required TargetHands targetHands,
  }) {
    if (deviceSessions.isEmpty) {
      return false;
    }
    
    switch (targetHands) {
      case TargetHands.left:
        return _hasValidLeftHandData(deviceSessions);
        
      case TargetHands.right:
        return _hasValidRightHandData(deviceSessions);
        
      case TargetHands.both:
        return _hasValidBothHandsData(deviceSessions);
    }
  }
  
  /// Check if device has valid left hand data (at least one session with left ≥ 3kg)
  bool _hasValidLeftHandData(List<MaxPullSessionEntity> sessions) {
    return sessions.any((session) => session.maxPullLeft >= minValidPullValue);
  }
  
  /// Check if device has valid right hand data (at least one session with right ≥ 3kg)
  bool _hasValidRightHandData(List<MaxPullSessionEntity> sessions) {
    return sessions.any((session) => session.maxPullRight >= minValidPullValue);
  }
  
  /// Check if device has valid data for both hands (separate sessions OK)
  bool _hasValidBothHandsData(List<MaxPullSessionEntity> sessions) {
    final hasValidLeft = sessions.any((session) => session.maxPullLeft >= minValidPullValue);
    final hasValidRight = sessions.any((session) => session.maxPullRight >= minValidPullValue);
    return hasValidLeft && hasValidRight;
  }
  
  /// Get specific validation error message for missing data
  String getValidationErrorMessage({
    required String deviceName,
    required TargetHands targetHands,
    required bool hasAnyData,
    List<MaxPullSessionEntity>? deviceSessions,
  }) {
    if (!hasAnyData) {
      return 'No max pull sessions found for $deviceName. Please complete at least one max pull session with this device.';
    }
    
    // Check what data exists to provide more specific error messages
    final hasLeftData = deviceSessions?.any((s) => s.maxPullLeft >= minValidPullValue) ?? false;
    final hasRightData = deviceSessions?.any((s) => s.maxPullRight >= minValidPullValue) ?? false;
    
    switch (targetHands) {
      case TargetHands.left:
        if (hasRightData && !hasLeftData) {
          return '$deviceName has right-hand data only. Please complete a left-hand max pull session (minimum ${minValidPullValue.toStringAsFixed(0)}kg required).';
        }
        return '$deviceName has no valid left-hand data (minimum ${minValidPullValue.toStringAsFixed(0)}kg required). Please complete a left-hand max pull session.';
        
      case TargetHands.right:
        if (hasLeftData && !hasRightData) {
          return '$deviceName has left-hand data only. Please complete a right-hand max pull session (minimum ${minValidPullValue.toStringAsFixed(0)}kg required).';
        }
        return '$deviceName has no valid right-hand data (minimum ${minValidPullValue.toStringAsFixed(0)}kg required). Please complete a right-hand max pull session.';
        
      case TargetHands.both:
        if (hasLeftData && !hasRightData) {
          return '$deviceName has only left-hand data. Please complete a right-hand max pull session to enable both-hands training (minimum ${minValidPullValue.toStringAsFixed(0)}kg per hand required).';
        } else if (hasRightData && !hasLeftData) {
          return '$deviceName has only right-hand data. Please complete a left-hand max pull session to enable both-hands training (minimum ${minValidPullValue.toStringAsFixed(0)}kg per hand required).';
        }
        // Note: Removed the "separate sessions" error case since we now accept separate sessions for both-hands mode
        return '$deviceName lacks valid data for both hands (minimum ${minValidPullValue.toStringAsFixed(0)}kg per hand required). Please complete max pull sessions for both hands.';
    }
  }
  
  /// Calculate device + hand specific statistics for percentage modes
  DeviceHandStatistics? calculateDeviceHandStatistics({
    required List<MaxPullSessionEntity> deviceSessions,
    required TargetHands targetHands,
  }) {
    if (deviceSessions.isEmpty) {
      return null;
    }
    
    // Filter sessions based on minimum threshold
    final validSessions = _filterValidSessions(deviceSessions, targetHands);
    
    if (validSessions.isEmpty) {
      return null;
    }
    
    // Calculate statistics based on target hands
    switch (targetHands) {
      case TargetHands.left:
        return _calculateLeftHandStats(validSessions);
        
      case TargetHands.right:
        return _calculateRightHandStats(validSessions);
        
      case TargetHands.both:
        return _calculateBothHandsStats(validSessions);
    }
  }
  
  List<MaxPullSessionEntity> _filterValidSessions(
    List<MaxPullSessionEntity> sessions,
    TargetHands targetHands,
  ) {
    switch (targetHands) {
      case TargetHands.left:
        return sessions.where((s) => s.maxPullLeft >= minValidPullValue).toList();
        
      case TargetHands.right:
        return sessions.where((s) => s.maxPullRight >= minValidPullValue).toList();
        
      case TargetHands.both:
        // For both hands mode, include all sessions that have valid data for either hand
        // Statistics calculation will handle combining the data appropriately
        return sessions.where((s) => 
          s.maxPullLeft >= minValidPullValue || 
          s.maxPullRight >= minValidPullValue
        ).toList();
    }
  }
  
  DeviceHandStatistics _calculateLeftHandStats(List<MaxPullSessionEntity> sessions) {
    final leftValues = sessions.map((s) => s.maxPullLeft).toList();
    return DeviceHandStatistics(
      maxValue: leftValues.reduce((a, b) => a > b ? a : b),
      averageValue: leftValues.reduce((a, b) => a + b) / leftValues.length,
      sessionCount: sessions.length,
    );
  }
  
  DeviceHandStatistics _calculateRightHandStats(List<MaxPullSessionEntity> sessions) {
    final rightValues = sessions.map((s) => s.maxPullRight).toList();
    return DeviceHandStatistics(
      maxValue: rightValues.reduce((a, b) => a > b ? a : b),
      averageValue: rightValues.reduce((a, b) => a + b) / rightValues.length,
      sessionCount: sessions.length,
    );
  }
  
  DeviceHandStatistics _calculateBothHandsStats(List<MaxPullSessionEntity> sessions) {
    // For both hands mode, return the overall best statistics (not limited by weaker hand)
    // The actual training system will use hand-specific values when needed
    final leftValues = sessions
        .where((s) => s.maxPullLeft >= minValidPullValue)
        .map((s) => s.maxPullLeft)
        .toList();
    final rightValues = sessions
        .where((s) => s.maxPullRight >= minValidPullValue)
        .map((s) => s.maxPullRight)
        .toList();
    
    if (leftValues.isEmpty && rightValues.isEmpty) {
      // No valid data for either hand
      final allValues = sessions.map((s) => s.maxPullLeft > s.maxPullRight ? s.maxPullLeft : s.maxPullRight).toList();
      return DeviceHandStatistics(
        maxValue: allValues.reduce((a, b) => a > b ? a : b),
        averageValue: allValues.reduce((a, b) => a + b) / allValues.length,
        sessionCount: sessions.length,
      );
    }
    
    // Combine all valid values from both hands to get overall statistics
    final allValidValues = [...leftValues, ...rightValues];
    
    return DeviceHandStatistics(
      maxValue: allValidValues.reduce((a, b) => a > b ? a : b),
      averageValue: allValidValues.reduce((a, b) => a + b) / allValidValues.length,
      sessionCount: sessions.length,
    );
  }
}

/// Statistics for device + hand combination
class DeviceHandStatistics {
  final double maxValue;
  final double averageValue;
  final int sessionCount;
  
  const DeviceHandStatistics({
    required this.maxValue,
    required this.averageValue,
    required this.sessionCount,
  });
}