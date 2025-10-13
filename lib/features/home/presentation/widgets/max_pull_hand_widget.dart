import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/best_max_pull_controller.dart';

class MaxPullUnifiedWidget extends ConsumerWidget {
  final double leftMaxPullValue;
  final double rightMaxPullValue;
  final bool isLoading;
  final DateTime? leftMaxPullDate;
  final DateTime? rightMaxPullDate;
  final String? leftDeviceName;
  final String? rightDeviceName;

  const MaxPullUnifiedWidget({
    super.key,
    required this.leftMaxPullValue,
    required this.rightMaxPullValue,
    this.isLoading = false,
    this.leftMaxPullDate,
    this.rightMaxPullDate,
    this.leftDeviceName,
    this.rightDeviceName,
  });

  String _getTitle(String? deviceName) {
    if (deviceName == null || deviceName.isEmpty) {
      return 'Max Pull Best';
    }
    return 'Max $deviceName';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    final controller = ref.read(bestMaxPullControllerProvider.notifier);
    final availableDevices = controller.availableDevices;
    final selectedDeviceId = controller.selectedDeviceId;
    final selectedDeviceName = controller.selectedDeviceName;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF3B3E46),
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Shared title at top
          Padding(
            padding: EdgeInsets.only(
              top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
            child: Text(
              _getTitle(selectedDeviceName),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.0,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          // Device dropdown
          if (availableDevices.isNotEmpty) ...[
            SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                vertical: ResponsiveUtils.responsiveSpacing(context, 2),
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedDeviceId,
                  isDense: true,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF3B3E46),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                      ),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: Theme.of(context).colorScheme.primary,
                    size: ResponsiveUtils.responsiveIconSize(context, 20),
                  ),
                  items: availableDevices.map((device) {
                    return DropdownMenuItem<String>(
                      value: device.id,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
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
                                    fontSize:
                                        ResponsiveUtils.responsiveFontScale(context) *
                                            12,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newDeviceId) {
                    if (newDeviceId != null) {
                      controller.setSelectedDevice(newDeviceId);
                    }
                  },
                ),
              ),
            ),
          ],

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Left and Right sections divided
          Expanded(
            child: isLoading
                ? _buildLoadingState(context)
                : Row(
                    children: [
                      // Left hand section
                      Expanded(
                        child: _buildHandSection(
                          context,
                          'LEFT',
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
                        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      ),

                      // Right hand section
                      Expanded(
                        child: _buildHandSection(
                          context,
                          'RIGHT',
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

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: SizedBox(
        width: ResponsiveUtils.responsiveIconSize(context, 24),
        height: ResponsiveUtils.responsiveIconSize(context, 24),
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
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              fontSize: ResponsiveUtils.responsiveFontScale(context) * 10,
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
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: ResponsiveUtils.responsiveFontScale(context) * 30,
                    ),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                      fontSize: ResponsiveUtils.responsiveFontScale(context) * 14,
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
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            // Device name if available
            if (deviceName != null && deviceName.isNotEmpty) ...[
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                deviceName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.8),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ] else ...[
            Text(
              '--',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: FontWeight.w700,
                fontSize: ResponsiveUtils.responsiveFontScale(context) * 20,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              'No data',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: FontWeight.w500,
                fontSize: ResponsiveUtils.responsiveFontScale(context) * 10,
              ),
            ),
          ],
        ],
      ),
    );
  }
}