import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Compact security indicator widget for showing authentication status
class SecurityIndicatorWidget extends ConsumerWidget {
  final bool isAuthenticated;
  final bool isAuthenticating;
  final String? deviceName;
  final VoidCallback? onTap;
  final bool showLabel;
  final SecurityIndicatorSize size;
  
  const SecurityIndicatorWidget({
    super.key,
    required this.isAuthenticated,
    this.isAuthenticating = false,
    this.deviceName,
    this.onTap,
    this.showLabel = true,
    this.size = SecurityIndicatorSize.medium,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    final iconSize = _getIconSize();
    final fontSize = _getFontSize();
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: showLabel ? 8 : 4,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: _getBackgroundColor(colorScheme),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getBorderColor(colorScheme),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAuthenticating) ...[
              SizedBox(
                width: iconSize,
                height: iconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                ),
              ),
            ] else ...[
              Icon(
                _getSecurityIcon(),
                color: _getIconColor(colorScheme),
                size: iconSize,
              ),
            ],
            
            if (showLabel) ...[
              const SizedBox(width: 6),
              Text(
                _getStatusText(),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: _getTextColor(colorScheme),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  IconData _getSecurityIcon() {
    if (isAuthenticated) return Icons.verified_user;
    return Icons.security;
  }
  
  Color _getBackgroundColor(ColorScheme colorScheme) {
    if (isAuthenticating) {
      return colorScheme.primaryContainer.withValues(alpha: 0.1);
    }
    if (isAuthenticated) {
      return Colors.green.withValues(alpha: 0.1);
    }
    return colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
  }
  
  Color _getBorderColor(ColorScheme colorScheme) {
    if (isAuthenticating) {
      return colorScheme.primary.withValues(alpha: 0.3);
    }
    if (isAuthenticated) {
      return Colors.green.withValues(alpha: 0.3);
    }
    return colorScheme.outline.withValues(alpha: 0.3);
  }
  
  Color _getIconColor(ColorScheme colorScheme) {
    if (isAuthenticated) return Colors.green;
    return colorScheme.onSurface.withValues(alpha: 0.6);
  }
  
  Color _getTextColor(ColorScheme colorScheme) {
    if (isAuthenticating) return colorScheme.primary;
    if (isAuthenticated) return Colors.green;
    return colorScheme.onSurface.withValues(alpha: 0.7);
  }
  
  String _getStatusText() {
    if (isAuthenticating) return 'Authenticating...';
    if (isAuthenticated) return 'Secure';
    return 'Not Authenticated';
  }
  
  double _getIconSize() {
    switch (size) {
      case SecurityIndicatorSize.small:
        return 12;
      case SecurityIndicatorSize.medium:
        return 16;
      case SecurityIndicatorSize.large:
        return 20;
    }
  }
  
  double _getFontSize() {
    switch (size) {
      case SecurityIndicatorSize.small:
        return 10;
      case SecurityIndicatorSize.medium:
        return 12;
      case SecurityIndicatorSize.large:
        return 14;
    }
  }
}

/// Size options for the security indicator
enum SecurityIndicatorSize {
  small,
  medium,
  large,
}

/// Convenience widget for device list items
class DeviceSecurityBadge extends ConsumerWidget {
  final bool isAuthenticated;
  final bool isAuthenticating;
  final VoidCallback? onTap;
  
  const DeviceSecurityBadge({
    super.key,
    required this.isAuthenticated,
    this.isAuthenticating = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isAuthenticated && !isAuthenticating) {
      return const SizedBox.shrink();
    }
    
    return SecurityIndicatorWidget(
      isAuthenticated: isAuthenticated,
      isAuthenticating: isAuthenticating,
      onTap: onTap,
      showLabel: false,
      size: SecurityIndicatorSize.small,
    );
  }
}

/// Authentication phase indicator for detailed progress
class AuthenticationPhaseWidget extends ConsumerWidget {
  final int progress;
  final String? currentPhase;
  final bool hasError;
  
  const AuthenticationPhaseWidget({
    super.key,
    required this.progress,
    this.currentPhase,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              'Authentication Progress',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            Text(
              '$progress%',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Progress bar
        LinearProgressIndicator(
          value: progress / 100.0,
          backgroundColor: colorScheme.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation<Color>(
            hasError ? colorScheme.error : colorScheme.primary,
          ),
        ),
        
        if (currentPhase != null) ...[
          const SizedBox(height: 6),
          Text(
            currentPhase!,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
        
        const SizedBox(height: 8),
        
        // Phase indicators
        Row(
          children: [
            _buildPhaseIndicator(
              'Phase 1: App → Device',
              progress >= 50,
              colorScheme,
            ),
            const SizedBox(width: 12),
            _buildPhaseIndicator(
              'Phase 2: Device → App',
              progress >= 100,
              colorScheme,
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildPhaseIndicator(String label, bool isComplete, ColorScheme colorScheme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 12,
          color: isComplete 
              ? (hasError ? colorScheme.error : Colors.green)
              : colorScheme.onSurface.withValues(alpha: 0.3),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}