import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/domain/entities/ble_device_entity.dart';
import '../controllers/home_controller.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool _calendarError = false;
  final CalendarFormat _calendarFormat = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _focusedDay = today;
    _selectedDay = today;
  }

  void _resetCalendar() {
    if (mounted) {
      setState(() {
        _calendarError = false;
        final today = DateTime.now();
        _focusedDay = today;
        _selectedDay = today;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    // Watch the auto-load provider to trigger profile loading when user is available
    ref.watch(autoLoadUserProfileProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

              // Header section with welcome and pair device button
              _buildHeaderSection(context),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),

              // Calendar section
              _buildCalendarSection(context),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    try {
      final profileState = ref.watch(profileControllerProvider);
      final currentUser = ref.watch(currentUserProvider);

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome message - give it more space
          Expanded(
            child: _buildWelcomeMessage(context, profileState, currentUser),
          ),

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 12)),

          // Pair Device button - fixed width
          _buildPairDeviceButton(context),
        ],
      );
    } catch (e) {
      // Fallback header if provider fails
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: Theme.of(context).textTheme.titleMedium!.fontSize,
                  ),
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
          _buildPairDeviceButton(context),
        ],
      );
    }
  }

  Widget _buildWelcomeMessage(
      BuildContext context, ProfileState profileState, dynamic currentUser) {
    String userName = '';

    try {
      // Show username if profile data exists, regardless of loading state
      if (profileState.profile != null &&
          profileState.profile!.username != null &&
          profileState.profile!.username!.isNotEmpty) {
        userName = profileState.profile!.username!;
      }
    } catch (e) {
      // Fallback to empty username if profile access fails
      userName = '';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * ResponsiveUtils.responsiveFontScale(context),
              ),
        ),
        if (userName.isNotEmpty)
          Text(
            userName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * ResponsiveUtils.responsiveFontScale(context),
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Widget _buildPairDeviceButton(BuildContext context) {
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final deviceState = ref.watch(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;
    final connectedDevice =
        isConnected ? deviceState.connectedDevices.first : null;

    // Determine button text and battery display
    String buttonText = 'Pair Device';

    return GestureDetector(
      onTap: () {
        if (!isConnected) {
          ref
              .read(homeControllerProvider.notifier)
              .showDevicePairingDialog(context);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
        decoration: BoxDecoration(
          color: isConnected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, 35),
          ),
          border: Border.all(
            color: isConnected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isConnected) ...[
              Icon(
                Icons.bluetooth,
                color:
                    Theme.of(context).colorScheme.secondaryContainer, // Orange
                size: ResponsiveUtils.responsiveIconSize(context, 16),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
            ],
            if (!isSmallScreen || ResponsiveUtils.isTablet(context))
              isConnected
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(
                                  context, 16),
                            ),
                            SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs)),
                            Text(
                              'Connected',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        if (connectedDevice?.hasBatteryLevel == true)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.battery_std,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.7),
                                size: ResponsiveUtils.responsiveIconSize(
                                    context, 14),
                              ),
                              SizedBox(
                                  width: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.xs)),
                              Text(
                                connectedDevice!.batteryLevelText,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontSize: Theme.of(context).textTheme.labelSmall!.fontSize! *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      fontWeight: FontWeight.normal,
                                    ),
                              ),
                            ],
                          ),
                      ],
                    )
                  : Text(
                      buttonText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer, // Orange
                            fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.normal,
                          ),
                    ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: _calendarError
          ? _buildCalendarErrorState(context)
          : _buildCalendar(context),
    );
  }

  Widget _buildCalendarErrorState(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.calendar_today,
          size: 48,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 16),
        Text(
          'Calendar temporarily unavailable',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.7),
              ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _resetCalendar,
          child: Text(
            'Retry',
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondaryContainer,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar(BuildContext context) {
    return TableCalendar<dynamic>(
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      calendarFormat: _calendarFormat,
      availableCalendarFormats: const {
        CalendarFormat.week: 'Week',
      },
      startingDayOfWeek: StartingDayOfWeek.monday,
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        weekendTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.normal,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.normal,
            ),
        holidayTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.normal,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.normal,
            ),
        defaultTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.normal,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.normal,
            ),
        selectedTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  fontWeight: FontWeight.bold,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.secondaryContainer,
              fontWeight: FontWeight.bold,
            ),
        todayTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
        selectedDecoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .secondaryContainer
              .withValues(alpha: 0.2),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.secondaryContainer,
            width: 1,
          ),
        ),
        todayDecoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        defaultDecoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
        ),
        weekendDecoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
        ),
        holidayDecoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
        ),
        cellMargin: const EdgeInsets.all(4),
      ),
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        leftChevronIcon: Icon(
          Icons.chevron_left,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        rightChevronIcon: Icon(
          Icons.chevron_right,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
        weekendStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
      ),
      onDaySelected: (selectedDay, focusedDay) {
        if (mounted) {
          try {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          } catch (e) {
            _handleCalendarError();
          }
        }
      },
      onPageChanged: (focusedDay) {
        if (mounted) {
          try {
            setState(() {
              _focusedDay = focusedDay;
            });
          } catch (e) {
            _handleCalendarError();
          }
        }
      },
    );
  }

  void _handleCalendarError() {
    if (mounted) {
      setState(() {
        _calendarError = true;
      });
    }
  }
}
