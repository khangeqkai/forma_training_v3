import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/training_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../train/presentation/train_strings.dart';
import '../controllers/best_max_pull_controller.dart';
import '../home_strings.dart';
import 'home_card_controls.dart';

/// Home card: the best max pull of each hand, all time, on the picked device.
class MaxPullUnifiedWidget extends ConsumerWidget {
  final double leftMaxPullValue;
  final double rightMaxPullValue;
  final bool isLoading;

  /// Why the best max pull could not be loaded; shown instead of the hands.
  final String? errorMessage;
  final DateTime? leftMaxPullDate;
  final DateTime? rightMaxPullDate;

  /// No device is chosen yet: the card asks for one instead of the hands.
  final bool needsDevice;

  const MaxPullUnifiedWidget({
    super.key,
    required this.leftMaxPullValue,
    required this.rightMaxPullValue,
    this.isLoading = false,
    this.errorMessage,
    this.leftMaxPullDate,
    this.rightMaxPullDate,
    this.needsDevice = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    // Watched so the device picker appears once the devices are loaded
    ref.watch(bestMaxPullControllerProvider);
    final controller = ref.read(bestMaxPullControllerProvider.notifier);
    final availableDevices = controller.availableDevices;

    return InsightCard(
      title: HomeStrings.bestMaxPull,
      trailing: availableDevices.isEmpty
          ? null
          : HomeDevicePicker(
              devices: availableDevices,
              selectedId: controller.selectedDeviceId,
              onChanged: (deviceId) {
                controller
                    .setSelectedDevice(deviceId)
                    .catchError((Object error) {
                  if (context.mounted) {
                    SnackBarService.showError(
                        context, HomeStrings.deviceChoiceNotSaved(error));
                  }
                });
              },
            ),
      child: ContentSwap(
        child: isLoading
            ? const InsightPlaceholder.handBoxes(key: ValueKey('loading'))
            : errorMessage != null
                ? HomeCardPlaceholder(
                    key: const ValueKey('error'),
                    child: _error(context, errorMessage!))
                : needsDevice
                    ? HomeCardPlaceholder(
                        key: const ValueKey('needs-device'),
                        child: Text(
                          HomeStrings.chooseDeviceAbove,
                          textAlign: TextAlign.center,
                          style: InsightText.label(context),
                        ),
                      )
                    : InsightHandBoxes(
                        key: const ValueKey('content'),
                        left: _hand(context, TrainStrings.leftHandFull,
                            leftMaxPullValue, leftMaxPullDate, isMetric),
                        right: _hand(context, TrainStrings.rightHandFull,
                            rightMaxPullValue, rightMaxPullDate, isMetric),
                      ),
      ),
    );
  }

  Widget _error(BuildContext context, String message) {
    return FirstSyncGate(
      compact: true,
      error: message,
      child: Text(
        HomeStrings.bestMaxPullFailed(message),
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  List<Widget> _hand(BuildContext context, String handLabel, double kg,
      DateTime? date, bool isMetric) {
    final label = Text(handLabel, style: InsightText.label(context));
    const gap = SizedBox(
        height: AppSpacing.xs);
    if (kg <= 0) {
      final dim = Theme.of(context)
          .colorScheme
          .primary
          .withValues(alpha: AppOpacity.x40);
      return [
        label,
        gap,
        Text(HomeStrings.noValueDash,
            style: InsightText.value(context).copyWith(color: dim)),
        Text(HomeStrings.noData,
            style: InsightText.label(context).copyWith(color: dim)),
      ];
    }
    final shown = isMetric ? kg : UnitConversionService.kgToLbs(kg);
    return [
      label,
      gap,
      InsightValue(
          value: shown.toStringAsFixed(1),
          unit: isMetric
              ? MaxPullInsightStrings.valueModeKg
              : MaxPullInsightStrings.valueModeLbs),
      if (date != null)
        Text(DateFormat('d MMM yyyy').format(date),
            style: InsightText.quietNumber(context)),
    ];
  }
}
