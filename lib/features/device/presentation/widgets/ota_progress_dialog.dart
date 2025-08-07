import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/ota_session_entity.dart';
import '../controllers/ota_controller.dart';

class OtaProgressDialog extends ConsumerWidget {
  final VoidCallback? onCancel;

  const OtaProgressDialog({
    super.key,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otaState = ref.watch(otaControllerProvider);
    final theme = Theme.of(context);
    
    // Debug: Print the current state values (disabled for production)
    // debugPrint('DEBUG: UI Progress Dialog - isOtaInProgress: ${otaState.isOtaInProgress}, progressPercentage: ${otaState.progressPercentage}');
    // debugPrint('DEBUG: UI Progress Dialog - currentStatus.progressPercentage: ${otaState.currentStatus?.progressPercentage}');

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: AppBorderRadii.large,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            width: ResponsiveUtils.responsiveSpacing(context, 400),
            decoration: BoxDecoration(
              color: AppColors.glassOverlay,
              borderRadius: AppBorderRadii.large,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                width: 1.0,
              ),
            ),
            child: Padding(
              padding: AppEdgeInsets.xl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(theme, otaState),
                  AppSizedBox.heightXl,
                  _buildProgressSection(theme, otaState),
                  AppSizedBox.heightXl,
                  _buildStatusSection(theme, otaState),
                  if (otaState.currentSession != null &&
                      otaState.currentSession!.isActive) ...[
                    AppSizedBox.heightXl,
                    _buildTransferInfo(theme, otaState.currentSession!),
                  ],
                  AppSizedBox.heightXl,
                  _buildActionButtons(context, ref, theme, otaState),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, OtaControllerState state) {
    IconData icon;
    Color iconColor;
    String title;

    if (state.currentSession?.isCompleted == true) {
      icon = Icons.check_circle;
      iconColor = theme.colorScheme.primary;
      title = 'Update Completed';
    } else if (state.currentSession?.isFailed == true || state.hasError) {
      icon = Icons.error;
      iconColor = theme.colorScheme.error;
      title = 'Update Failed';
    } else if (state.currentSession?.isAborted == true) {
      icon = Icons.cancel;
      iconColor = theme.colorScheme.secondary;
      title = 'Update Cancelled';
    } else {
      icon = Icons.system_update;
      iconColor = theme.colorScheme.primary;
      title = 'Updating Firmware';
    }

    return Column(
      children: [
        Icon(
          icon,
          size: 48,
          color: iconColor,
        ),
        AppSizedBox.heightMd,
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        if (state.selectedFirmware != null) ...[
          AppSizedBox.heightSm,
          Text(
            'Version ${state.selectedFirmware!.version}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgressSection(ThemeData theme, OtaControllerState state) {
    final progress = state.progressPercentage / 100;
    final isIndeterminate = state.isOtaInProgress && progress == 0.0;

    return Column(
      children: [
        Container(
          height: 8.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.0),
            color: theme.colorScheme.surface.withValues(alpha: 0.3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: isIndeterminate
                ? LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  )
                : LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  ),
          ),
        ),
        AppSizedBox.heightMd,
        Text(
          '${state.progressPercentage}%',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection(ThemeData theme, OtaControllerState state) {
    String statusText;
    Color? statusColor;

    if (state.hasError) {
      statusText = state.error!;
      statusColor = theme.colorScheme.error;
    } else if (state.currentSession?.currentPhase != null) {
      statusText = state.currentSession!.currentPhase!;
      statusColor = null;
    } else {
      statusText = state.statusMessage;
      statusColor = null;
    }

    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: AppBorderRadii.small,
      ),
      child: Row(
        children: [
          if (state.hasError)
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.error,
              size: AppIconSizes.small,
            )
          else if (state.isOtaInProgress)
            SizedBox(
              width: AppIconSizes.small,
              height: AppIconSizes.small,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            )
          else
            Icon(
              Icons.info_outline,
              color: theme.colorScheme.primary,
              size: AppIconSizes.small,
            ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              statusText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusColor ?? theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferInfo(ThemeData theme, OtaSessionEntity session) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoItem(
            theme,
            'Transfer Rate',
            session.transferRateFormatted,
            Icons.speed,
          ),
        ),
        AppSizedBox.widthMd,
        Expanded(
          child: _buildInfoItem(
            theme,
            'Time Remaining',
            session.estimatedTimeRemainingFormatted,
            Icons.timer,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: AppEdgeInsets.sm,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.05),
        borderRadius: AppBorderRadii.small,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppIconSizes.small,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          AppSizedBox.heightXs,
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          AppSizedBox.heightXs,
          Text(
            value,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    OtaControllerState state,
  ) {
    final canCancel = state.isOtaInProgress && !state.currentSession!.isActive;
    final isCompleted = state.currentSession?.isCompleted == true;
    final hasFailed = state.currentSession?.isFailed == true || state.hasError;
    final isAborted = state.currentSession?.isAborted == true;

    if (isCompleted || hasFailed || isAborted) {
      return Row(
        children: [
          if (hasFailed)
            Expanded(
              child: OutlinedButton(
                onPressed: () => _retryUpdate(ref),
                child: const Text('Retry'),
              ),
            ),
          if (hasFailed) AppSizedBox.widthSm,
          Expanded(
            child: FilledButton(
              onPressed: () => _closeDialog(context, ref),
              child: Text(isCompleted ? 'Done' : 'Close'),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: canCancel ? () => _cancelUpdate(ref) : null,
            child: const Text('Cancel'),
          ),
        ),
      ],
    );
  }

  void _cancelUpdate(WidgetRef ref) {
    ref.read(otaControllerProvider.notifier).abortOtaUpdate();
  }

  void _retryUpdate(WidgetRef ref) {
    // Reset and restart the update process
    ref.read(otaControllerProvider.notifier).resetOtaState();
    onCancel?.call();
  }

  void _closeDialog(BuildContext context, WidgetRef ref) {
    ref.read(otaControllerProvider.notifier).hideProgress();
    Navigator.of(context).pop();
    onCancel?.call();
  }

  /// Show the OTA progress dialog
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onCancel,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => OtaProgressDialog(onCancel: onCancel),
    );
  }
}