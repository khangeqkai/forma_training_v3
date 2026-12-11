import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';
import '../training_session_strings.dart';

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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final canAct = !_isTaring && !_deviceLost;

    // Back must cancel like the Cancel button: training mode is already
    // streaming, and popping the route alone would leave it running.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isTaring && !_deviceLost) widget.onCancel();
      },
      child: GlassDialog(
        child: Padding(
          padding: AppEdgeInsets.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DialogIconBadge(Icons.balance_outlined),
              AppSizedBox.heightMd,
              Text(
                TrainStrings.zeroTitle,
                style: textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              AppSizedBox.heightSm,
              Text(
                TrainStrings.zeroDontPull,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                ),
                textAlign: TextAlign.center,
              ),
              AppSizedBox.heightMd,
              InkWell(
                onTap: canAct ? _handleTare : null,
                borderRadius: AppBorderRadii.md,
                child: Padding(
                  padding: AppEdgeInsets.md,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        shownValue.toStringAsFixed(1),
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      AppSizedBox.widthSm,
                      Text(
                        isMetric ? TrainStrings.unitKg : TrainStrings.unitLbs,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface
                              .withValues(alpha: AppOpacity.x60),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                _error ??
                    (_isTaring ? TrainStrings.zeroing : TrainStrings.tapToZero),
                style: textTheme.bodySmall?.copyWith(
                  color: _error != null
                      ? colorScheme.error
                      : colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                ),
                textAlign: TextAlign.center,
              ),
              AppSizedBox.heightLg,
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: canAct ? widget.onCancel : null,
                      child: const Text(TrainStrings.cancel),
                    ),
                  ),
                  AppSizedBox.widthSm,
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: canAct ? widget.onContinue : null,
                      child: const Text(TrainStrings.startWorkout),
                    ),
                  ),
                ],
              ),
            ],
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
        _error = TrainingSessionStrings.tareFailed('$e');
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