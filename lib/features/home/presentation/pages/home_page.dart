import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../controllers/best_max_pull_controller.dart';
import '../widgets/best_max_pull_widgets_row.dart';
import '../widgets/seven_day_effort_chart_widget.dart';
import '../widgets/max_pull_chart_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with WidgetsBindingObserver {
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
    WidgetsBinding.instance.addObserver(this);
    
    // Initial battery refresh and load best max pull data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshBatteryIfConnected();
      _loadBestMaxPullData();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh battery when app resumes
      _refreshBatteryIfConnected();
    }
  }
  
  void _refreshBatteryIfConnected() {
    final deviceState = ref.read(deviceControllerProvider);
    if (deviceState.connectedDevices.isNotEmpty) {
      ref.read(deviceControllerProvider.notifier).refreshBatteryLevels();
    }
  }

  void _loadBestMaxPullData() {
    ref.read(bestMaxPullControllerProvider.notifier).loadBestStats(upToDate: _selectedDay);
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
        bottom: false, // Let MainNavigationPage handle bottom padding
        child: Column(
          children: [
            // Fixed top section (Header + Calendar)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

                  // Header section with welcome and pair device button
                  _buildHeaderSection(context),

                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Calendar section
                  _buildCalendarSection(context),
                ],
              ),
            ),

            // Scrollable content section
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                  right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                  bottom: AppSpacing.floatingNavSpacing, // Space for floating navigation bar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                    // Best max pull widgets
                    _buildBestMaxPullSection(context),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                    // 7-day effort chart
                    _buildSevenDayEffortSection(context),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                    // Max Pull chart
                    _buildMaxPullChartSection(context),

                    // Bottom padding for comfortable scrolling
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                  ],
                ),
              ),
            ),
          ],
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
          const PairDeviceButton(),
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
                    fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! * ResponsiveUtils.responsiveFontScale(context),
                    height: 1.0,
                  ),
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
          const PairDeviceButton(),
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
                fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! * ResponsiveUtils.responsiveFontScale(context),
                height: 1.0,
              ),
        ),
        if (userName.isNotEmpty)
          Text(
            userName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! * ResponsiveUtils.responsiveFontScale(context),
                  height: 1.0,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }


  Widget _buildCalendarSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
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
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        holidayTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        defaultTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        selectedTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.secondaryContainer,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        todayTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        selectedDecoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
        ),
        todayDecoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.rectangle,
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
                  fontSize: AppFontSizes.profileSubtitle,
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: AppFontSizes.profileSubtitle,
            ),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
        weekendStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ) ??
            TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
      ),
      onDaySelected: (selectedDay, focusedDay) {
        if (mounted) {
          try {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
            // Reload best max pull data for new selected date
            _loadBestMaxPullData();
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

  Widget _buildSevenDayEffortSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: SevenDayEffortChartWidget(
        selectedDate: _selectedDay,
      ),
    );
  }

  Widget _buildBestMaxPullSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: BestMaxPullWidgetsRow(
        selectedDate: _selectedDay,
      ),
    );
  }

  Widget _buildMaxPullChartSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: const MaxPullChartWidget(),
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
