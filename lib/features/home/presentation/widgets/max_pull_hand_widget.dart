import 'package:flutter/material.dart';
import '../../../train/presentation/train_strings.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/best_max_pull_controller.dart';
import '../home_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/widgets/glass_card.dart';

class MaxPullUnifiedWidget extends ConsumerWidget {
  final double leftMaxPullValue;
  final double rightMaxPullValue;
  final bool isLoading;

  /// Why the best max pull could not be loaded; shown instead of the hands.
  final String? errorMessage;
  final DateTime? leftMaxPullDate;
  final DateTime? rightMaxPullDate;
  final String? leftDeviceName;
  final String? rightDeviceName;

  const MaxPullUnifiedWidget({
    super.key,
    required this.leftMaxPullValue,
    required this.rightMaxPullValue,
    this.isLoading = false,
    this.errorMessage,
    this.leftMaxPullDate,
    this.rightMaxPullDate,
    this.leftDeviceName,
    this.rightDeviceName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    // Watched so the device picker appears once the devices are loaded
    ref.watch(bestMaxPullControllerProvider);
    final controller = ref.read(bestMaxPullControllerProvider.notifier);
    final availableDevices = controller.availableDevices;
    final selectedDeviceId = controller.selectedDeviceId;

    return GlassCard(
      child: Column(
        children: [
          // Title and dropdown in same row
          Padding(
            padding: EdgeInsets.fromLTRB(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: Row(
              children: [
                // "Max" label
                Text(
                  HomeStrings.max,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                // Device dropdown
                if (availableDevices.isNotEmpty)
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        vertical: ResponsiveUtils.responsiveSpacing(context, 2),
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x30),
                        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedDeviceId,
                          hint: Text(
                            HomeStrings.chooseDevice,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                          isDense: true,
                          isExpanded: true,
                          dropdownColor: AppColors.cardSurface,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                          ),
                          items: availableDevices.map((device) {
                            return DropdownMenuItem<String>(
                              value: device.id,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: AppSpacing.sm,
                                    height: AppSpacing.sm,
                                    decoration: BoxDecoration(
                                      color: device.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(
                                    width: ResponsiveUtils.responsiveSpacing(
                                        context, AppSpacing.xs),
                                  ),
                                  Expanded(
                                    child: Text(
                                      device.displayString,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newDeviceId) {
                            if (newDeviceId == null) return;
                            controller
                                .setSelectedDevice(newDeviceId)
                                .catchError((Object error) {
                              if (context.mounted) {
                                SnackBarService.showError(context,
                                    HomeStrings.deviceChoiceNotSaved(error));
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Left and Right sections divided
          Expanded(
            child: isLoading
                ? _buildLoadingState(context)
                : errorMessage != null
                ? _buildErrorState(context, errorMessage!)
                : Row(
                    children: [
                      // Left hand section
                      Expanded(
                        child: _buildHandSection(
                          context,
                          TrainStrings.leftHandFull,
                          leftMaxPullValue,
                          leftMaxPullDate,
                          leftDeviceName,
                          isMetric,
                        ),
                      ),

                      // Vertical divider
                      Container(
                        width: 1,
                        margin: EdgeInsets.symmetric(
                          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                        ),
                        color: Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x30),
                      ),

                      // Right hand section
                      Expanded(
                        child: _buildHandSection(
                          context,
                          TrainStrings.rightHandFull,
                          rightMaxPullValue,
                          rightMaxPullDate,
                          rightDeviceName,
                          isMetric,
                        ),
                      ),
                    ],
                  ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return FirstSyncGate(
      compact: true,
      error: message,
      child: _buildLoadErrorState(context, message),
    );
  }

  Widget _buildLoadErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
        child: Text(
          HomeStrings.bestMaxPullFailed(message),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: SizedBox(
        width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildHandSection(
    BuildContext context,
    String handLabel,
    double maxPullValue,
    DateTime? maxPullDate,
    String? deviceName,
    bool isMetric,
  ) {
    final displayValue = isMetric ? maxPullValue : UnitConversionService.kgToLbs(maxPullValue);
    final unit = isMetric ? 'kg' : 'lbs';
    final hasValue = maxPullValue > 0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Hand label
          Text(
            handLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

          // Max pull value
          if (hasValue) ...[
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: displayValue.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Date when max was achieved
            if (maxPullDate != null) ...[
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                DateFormat('MMM dd, yyyy').format(maxPullDate),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ] else ...[
            Text(
              '--',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              HomeStrings.noData,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x40),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}