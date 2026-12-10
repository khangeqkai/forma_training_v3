import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';

class PreTrainingTareDialog extends ConsumerStatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  /// The device dropped or stopped streaming before the workout began. The
  /// session page only handles a drop once it runs, so the workout must not
  /// start on this stream.
  final VoidCallback onDeviceLost;

  const PreTrainingTareDialog({
    super.key,
    required this.onContinue,
    required this.onCancel,
    required this.onDeviceLost,
  });

  @override
  ConsumerState<PreTrainingTareDialog> createState() => _PreTrainingTareDialogState();
}

class _PreTrainingTareDialogState extends ConsumerState<PreTrainingTareDialog> {
  bool _isTaring = false;
  bool _deviceLost = false; // Reported once; the dialog is closing
  String? _error;

  @override
  Widget build(BuildContext context) {
    ref.listen<TrainingLinkStatus>(
      trainingLinkControllerProvider.select((link) => link.status),
      (_, status) {
        if (_deviceLost) return;
        if (status == TrainingLinkStatus.reconnecting ||
            status == TrainingLinkStatus.lost) {
          _deviceLost = true;
          widget.onDeviceLost();
        }
      },
    );
    final trainingState = ref.watch(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final shownValue =
        isMetric ? currentValue : UnitConversionService.kgToLbs(currentValue);
    final colorScheme = Theme.of(context).colorScheme;

    // Back must cancel like the Cancel button: training mode is already
    // streaming, and popping the route alone would leave it running.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isTaring && !_deviceLost) widget.onCancel();
      },
      child: GlassDialog(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
        child: Padding(
          padding: AppEdgeInsets.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.balance_outlined,
                    color: colorScheme.primary,
                    size: AppIconSizes.lg,
                  ),
                  AppSizedBox.widthSm,
                  Expanded(
                    child: Text(
                      TrainStrings.tareCalibration,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              AppSizedBox.heightMd,
              
              // Instructions
              Text(
                TrainStrings.tareInstructions,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                ),
                textAlign: TextAlign.center,
              ),
              
              AppSizedBox.heightLg,
              
              // Current reading display
              Container(
                width: double.infinity,
                padding: AppEdgeInsets.md,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x05),
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      TrainStrings.currentReading,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    AppSizedBox.heightSm,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          shownValue.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        AppSizedBox.widthSm,
                        Text(
                          isMetric ? TrainStrings.unitKg : TrainStrings.unitLbs,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        
        // Error message
        if (_error != null) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withValues(alpha: AppOpacity.x80),
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              border: Border.all(
                color: colorScheme.error.withValues(alpha: AppOpacity.x50),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: colorScheme.error,
                  size: AppIconSizes.md,
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        
        // Action buttons
        Row(
          children: [
            // Tare button
            Expanded(
              child: _buildTareButton(context),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            // Continue button
            Expanded(
              child: _buildContinueButton(context),
            ),
          ],
        ),
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        
        // Cancel button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isTaring ? null : widget.onCancel,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
            ),
            child: const Text(TrainStrings.cancelTraining),
          ),
        ),
      ],
    ),
  ),
      ));
  }

  Widget _buildTareButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isTaring ? null : _handleTare,
        icon: _isTaring
            ? SizedBox(
                width: AppIconSizes.md,
                height: AppIconSizes.md,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                ),
              )
            : Icon(
                Icons.balance_outlined,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
        label: Text(_isTaring ? 'Taring...' : 'Tare'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.backgroundBottom,
          foregroundColor: colorScheme.onSurface,
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isTaring ? null : widget.onContinue,
        icon: Icon(
          Icons.play_arrow_rounded,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        ),
        label: const Text(TrainStrings.continueLabel),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
        ),
      ),
    );
  }

  Future<void> _handleTare() async {
    setState(() {
      _isTaring = true;
      _error = null;
    });

    try {
      final trainingController = ref.read(trainingModeControllerProvider.notifier);

      trainingController.performTareCalibration();

      // Small delay to show tare completed state
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      // The dialog closes itself when the device drops mid-tare.
      if (!mounted) return;
      setState(() {
        _error = 'Tare failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isTaring = false;
        });
      }
    }
  }
}