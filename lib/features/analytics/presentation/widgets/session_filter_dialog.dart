import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../controllers/session_filter_controller.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../../../train/domain/entities/session_rating_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class SessionFilterDialog extends ConsumerStatefulWidget {
  const SessionFilterDialog({super.key});

  @override
  ConsumerState<SessionFilterDialog> createState() => _SessionFilterDialogState();
}

class _SessionFilterDialogState extends ConsumerState<SessionFilterDialog> {
  late DateTime? _startDate;
  late DateTime? _endDate;
  late String? _sessionRating;
  late String? _deviceId;
  late String? _deviceName;

  @override
  void initState() {
    super.initState();
    final currentFilter = ref.read(sessionFilterControllerProvider);
    _startDate = currentFilter.startDate;
    _endDate = currentFilter.endDate;
    _sessionRating = currentFilter.sessionRating;
    _deviceId = currentFilter.deviceId;
    _deviceName = currentFilter.deviceName;
    
    // Load user devices
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 420,
                minHeight: 300,
                maxHeight: MediaQuery.of(context).size.height * 0.8, // 80% of screen height
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Filter Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.2),
                            colorScheme.secondaryContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.filter_list,
                        color: colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Filter Sessions',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Content
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date Range Filter
                            _buildSectionTitle(context, 'Date Range'),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            _buildDateRangeFilter(context),
                            
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                            
                            // Session Rating Filter
                            _buildSectionTitle(context, 'Session Rating'),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            _buildRatingFilter(context),
                            
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                            
                            // Device Filter
                            _buildSectionTitle(context, 'Device'),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            _buildDeviceFilter(context),
                            
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                            
                            // Action Buttons
                            Row(
                              children: [
                                // Clear Button - Material 3 Outlined Button
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _clearAllFilters,
                                    child: const Text('Clear All'),
                                  ),
                                ),
                                
                                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                                
                                // Apply Button - Material 3 Filled Button
                                Expanded(
                                  child: FilledButton(
                                    onPressed: _applyFilters,
                                    child: const Text('Apply'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
        fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
            ResponsiveUtils.responsiveFontScale(context),
      ),
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDatePickerField(
                context: context,
                label: 'Start Date',
                value: _startDate,
                onTap: () => _selectDate(context, isStartDate: true),
                onClear: () => setState(() => _startDate = null),
              ),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Expanded(
              child: _buildDatePickerField(
                context: context,
                label: 'End Date',
                value: _endDate,
                onTap: () => _selectDate(context, isStartDate: false),
                onClear: () => setState(() => _endDate = null),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDatePickerField({
    required BuildContext context,
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              ),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    ),
                    child: Text(
                      value != null ? _formatDate(value) : 'Select $label',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: value != null
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
                if (value != null)
                  IconButton(
                    onPressed: onClear,
                    icon: Icon(
                      Icons.clear,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(
                      right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingFilter(BuildContext context) {
    // Create list of options with "Any" as default
    final ratingOptions = <String, String?>{
      'Any': null,
      ...{for (var rating in SessionRating.allRatings) rating.displayName: rating.value}
    };

    return DropdownButtonFormField<String?>(
      initialValue: _sessionRating,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
      ),
      hint: const Text('Select session rating'),
      items: ratingOptions.entries.map((entry) {
        return DropdownMenuItem<String?>(
          value: entry.value,
          child: Text(entry.key),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _sessionRating = value;
        });
      },
    );
  }

  Widget _buildDeviceFilter(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    
    if (deviceState.isLoading && deviceState.devices.isEmpty) {
      return Container(
        height: 56,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    if (deviceState.error != null && deviceState.devices.isEmpty) {
      return Container(
        height: 56,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
          ),
        ),
        child: Center(
          child: Text(
            'Error loading devices',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      );
    }

    // Create device options with "Any" as default
    final deviceOptions = <String, String?>{
      'Any': null,
      ...{for (var device in deviceState.devices) device.displayString: device.id}
    };

    return SizedBox(
      width: double.infinity,
      child: DropdownButtonFormField<String?>(
        initialValue: _deviceId,
        isExpanded: true,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
        ),
        hint: const Text('Select device'),
        items: deviceOptions.entries.map((entry) {
        if (entry.value == null) {
          // "Any" option
          return DropdownMenuItem<String?>(
            value: entry.value,
            child: Text(entry.key),
          );
        } else {
          // Find the device for this option
          final device = deviceState.devices.firstWhere((d) => d.id == entry.value);
          return DropdownMenuItem<String?>(
            value: entry.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: device.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Flexible(
                  child: Text(
                    device.displayString,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }
      }).toList(),
      onChanged: (value) {
        setState(() {
          _deviceId = value;
          if (value != null) {
            final device = deviceState.devices.firstWhere((d) => d.id == value);
            _deviceName = device.nickname;
          } else {
            _deviceName = null;
          }
        });
      },
    ));
  }

  Future<void> _selectDate(BuildContext context, {required bool isStartDate}) async {
    final initialDate = isStartDate ? _startDate : _endDate;
    final firstDate = DateTime(2020);
    final lastDate = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (selectedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = selectedDate;
          // Ensure end date is not before start date
          if (_endDate != null && _endDate!.isBefore(selectedDate)) {
            _endDate = selectedDate;
          }
        } else {
          _endDate = selectedDate;
          // Ensure start date is not after end date
          if (_startDate != null && _startDate!.isAfter(selectedDate)) {
            _startDate = selectedDate;
          }
        }
      });
    }
  }

  void _clearAllFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _sessionRating = null;
      _deviceId = null;
      _deviceName = null;
    });
  }

  void _applyFilters() {
    ref.read(sessionFilterControllerProvider.notifier).updateDateRange(
      startDate: _startDate,
      endDate: _endDate,
    );
    ref.read(sessionFilterControllerProvider.notifier).updateSessionRating(_sessionRating);
    ref.read(sessionFilterControllerProvider.notifier).updateDevice(
      deviceId: _deviceId,
      deviceName: _deviceName,
    );

    // Reset pagination and reload sessions with filters
    ref.read(paginatedSessionsControllerProvider.notifier).loadInitialSessions();
    
    Navigator.of(context).pop();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }
}