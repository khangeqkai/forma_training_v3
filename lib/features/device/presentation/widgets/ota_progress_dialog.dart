import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ota_session_entity.dart';
import '../controllers/ota_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../device_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

class OtaProgressDialog extends ConsumerWidget {
  static const double _dialogMaxWidth = 400;

  final VoidCallback? onCancel;

  const OtaProgressDialog({
    super.key,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otaState = ref.watch(otaControllerProvider);
    final theme = Theme.of(context);

    return GlassDialog(
      maxWidth: _dialogMaxWidth,
      child: Padding(
        padding: AppEdgeInsets.xl,
        child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(theme, otaState),
                  const SizedBox(height: AppSpacing.xl),
                  _buildProgressSection(theme, otaState),
                  const SizedBox(height: AppSpacing.xl),
                  _buildStatusSection(theme, otaState),
                  if (otaState.currentSession != null &&
                      otaState.currentSession!.isActive) ...[
                    const SizedBox(height: AppSpacing.xl),
                    _buildTransferInfo(theme, otaState.currentSession!),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  _buildActionButtons(context, ref, theme, otaState),
                ],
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
      iconColor = AppColors.backgroundBottom;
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
          size: AppIconSizes.xl,
          color: iconColor,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        if (state.selectedFirmware != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            DeviceStrings.version(state.selectedFirmware!.version),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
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
          height: AppComponentSizes.bar,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
            color: AppColors.control.withValues(alpha: AppOpacity.x30),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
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
        const SizedBox(height: AppSpacing.md),
        Text(
          '${state.progressPercentage}%',
          style: theme.textTheme.headlineMedium?.copyWith(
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
        color: AppColors.control.withValues(alpha: AppOpacity.x10),
        borderRadius: AppBorderRadii.sm,
      ),
      child: Row(
        children: [
          if (state.hasError)
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.error,
              size: AppIconSizes.sm,
            )
          else if (state.isOtaInProgress)
            SizedBox(
              width: AppIconSizes.sm,
              height: AppIconSizes.sm,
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
              size: AppIconSizes.sm,
            ),
          const SizedBox(width: AppSpacing.sm),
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
        const SizedBox(width: AppSpacing.md),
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
        color: AppColors.control.withValues(alpha: AppOpacity.x05),
        borderRadius: AppBorderRadii.sm,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppIconSizes.sm,
            color: theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: AppFontWeight.emphasis,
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
    // Disable cancel during verification phase (100% progress but still active)
    final isVerifying = state.currentStatus?.isActive == true && 
                       state.progressPercentage >= 100;
    final canCancel = state.isOtaInProgress && !isVerifying;
    final isCompleted = state.currentSession?.isCompleted == true;
    final hasFailed = state.currentSession?.isFailed == true || state.hasError;
    final isAborted = state.currentSession?.isAborted == true;

    if (isCompleted || hasFailed || isAborted) {
      return Row(
        children: [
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
            child: Text(isVerifying ? 'Verifying...' : 'Cancel'),
          ),
        ),
      ],
    );
  }

  void _cancelUpdate(WidgetRef ref) {
    ref.read(otaControllerProvider.notifier).abortOtaUpdate();
  }

  /// Closing a finished update returns to the firmware list; the user starts
  /// the update again from there (the download is kept).
  void _closeDialog(BuildContext context, WidgetRef ref) {
    ref.read(otaControllerProvider.notifier).dismissFinishedSession();
    Navigator.of(context).pop();
    onCancel?.call();
  }

  /// Show the OTA progress dialog
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onCancel,
  }) {
    return showGlassDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => OtaProgressDialog(onCancel: onCancel),
    );
  }
}