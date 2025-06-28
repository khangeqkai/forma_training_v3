import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/authentication_state_entity.dart';
import '../../domain/entities/authentication_session_entity.dart';

/// Widget to display authentication status and progress
class AuthenticationStatusWidget extends ConsumerWidget {
  final bool isAuthenticating;
  final bool isAuthenticated;
  final int authenticationProgress;
  final String? authenticationError;
  final AuthenticationStateEntity? authenticationState;
  final AuthenticationSessionEntity? authenticationSession;
  final VoidCallback? onRetryAuthentication;
  final VoidCallback? onInvalidateSession;
  
  const AuthenticationStatusWidget({
    super.key,
    required this.isAuthenticating,
    required this.isAuthenticated,
    required this.authenticationProgress,
    this.authenticationError,
    this.authenticationState,
    this.authenticationSession,
    this.onRetryAuthentication,
    this.onInvalidateSession,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _getStatusIcon(),
                  color: _getStatusColor(colorScheme),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Device Authentication',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                if (isAuthenticated && authenticationSession != null)
                  _buildSecurityBadge(colorScheme),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Status description
            Text(
              _getStatusDescription(),
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Progress indicator or status details
            if (isAuthenticating) ...[
              _buildProgressIndicator(colorScheme),
            ] else if (isAuthenticated && authenticationSession != null) ...[
              _buildAuthenticatedDetails(colorScheme),
            ] else if (authenticationError != null) ...[
              _buildErrorDetails(colorScheme),
            ],
            
            const SizedBox(height: 16),
            
            // Action buttons
            _buildActionButtons(colorScheme),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProgressIndicator(ColorScheme colorScheme) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: authenticationProgress / 100.0,
          backgroundColor: colorScheme.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(
          '$authenticationProgress% Complete',
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
  
  Widget _buildAuthenticatedDetails(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.verified_user,
                color: colorScheme.primary,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Secure Connection Established',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          
          if (authenticationSession != null) ...[
            const SizedBox(height: 8),
            Text(
              'Session: ${authenticationSession!.sessionId.substring(0, 12)}...',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                fontFamily: 'monospace',
              ),
            ),
            Text(
              'Security Level: ${authenticationSession!.securityLevel}',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            if (authenticationSession!.deviceName != null)
              Text(
                'Device: ${authenticationSession!.deviceName}',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildErrorDetails(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: colorScheme.error,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Authentication Failed',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            authenticationError!,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSecurityBadge(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.security,
            color: colorScheme.onPrimary,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            'SECURE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButtons(ColorScheme colorScheme) {
    return Row(
      children: [
        if (authenticationError != null && onRetryAuthentication != null) ...[
          ElevatedButton.icon(
            onPressed: onRetryAuthentication,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry Authentication'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ],
        
        if (isAuthenticated && onInvalidateSession != null) ...[
          OutlinedButton.icon(
            onPressed: onInvalidateSession,
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('End Session'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
  
  IconData _getStatusIcon() {
    if (isAuthenticating) return Icons.sync;
    if (isAuthenticated) return Icons.verified_user;
    if (authenticationError != null) return Icons.error_outline;
    return Icons.security;
  }
  
  Color _getStatusColor(ColorScheme colorScheme) {
    if (isAuthenticating) return colorScheme.primary;
    if (isAuthenticated) return Colors.green;
    if (authenticationError != null) return colorScheme.error;
    return colorScheme.onSurface.withValues(alpha: 0.6);
  }
  
  String _getStatusDescription() {
    if (isAuthenticating) {
      return 'Performing HMAC-SHA256 bidirectional authentication...';
    }
    
    if (isAuthenticated) {
      return 'Device has been successfully authenticated and a secure session is active.';
    }
    
    if (authenticationError != null) {
      return 'Authentication failed. The device may not be genuine or may not support secure authentication.';
    }
    
    if (authenticationState != null) {
      return authenticationState!.statusDescription;
    }
    
    return 'Device authentication not started.';
  }
}