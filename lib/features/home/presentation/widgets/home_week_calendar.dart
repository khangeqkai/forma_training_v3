import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/calendar_session_entity.dart';
import '../providers/calendar_sessions_providers.dart';

/// Week calendar at the top of the home page. Days with a saved session carry
/// a dot.
class HomeWeekCalendar extends ConsumerStatefulWidget {
  const HomeWeekCalendar({super.key});

  @override
  ConsumerState<HomeWeekCalendar> createState() => _HomeWeekCalendarState();
}

class _HomeWeekCalendarState extends ConsumerState<HomeWeekCalendar> {
  static const double _dayFontSize = 12;

  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool _calendarError = false;

  void _resetCalendar() {
    setState(() {
      _calendarError = false;
      final today = DateTime.now();
      _focusedDay = today;
      _selectedDay = today;
    });
  }

  void _handleCalendarError() {
    if (mounted) setState(() => _calendarError = true);
  }

  /// The calendar hands out UTC midnights; sessions are keyed by local day.
  DateTime _dayKey(DateTime day) => DateTime(day.year, day.month, day.day);

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(calendarSessionsByDayProvider);
    final sessionsByDay = sessionsAsync.valueOrNull ?? const {};

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: _calendarError
          ? _buildCalendarErrorState(context)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCalendar(context, sessionsByDay),
                if (sessionsAsync.hasError) _buildLoadError(context),
              ],
            ),
    );
  }

  /// Shown only when the sessions can't be read, so missing dots are never
  /// mistaken for "no training".
  Widget _buildLoadError(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Text(
        "Couldn't load your training days",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _dayTextStyle(context, colorScheme.secondaryContainer),
      ),
    );
  }

  Widget _buildCalendarErrorState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.calendar_today,
          size: AppIconSizes.xxLarge,
          color: colorScheme.primary.withValues(alpha: 0.5),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Calendar temporarily unavailable',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.7),
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: _resetCalendar,
          child: Text(
            'Retry',
            style: TextStyle(color: colorScheme.secondaryContainer),
          ),
        ),
      ],
    );
  }

  TextStyle _dayTextStyle(BuildContext context, Color color) {
    return (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(
      color: color,
      fontWeight: FontWeight.w500,
      fontSize: _dayFontSize,
      fontFamily: 'Poppins',
    );
  }

  Widget _buildCalendar(
    BuildContext context,
    Map<DateTime, List<CalendarSessionEntity>> sessionsByDay,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final dayStyle = _dayTextStyle(context, colorScheme.primary);
    const noDecoration = BoxDecoration(
      color: Colors.transparent,
      shape: BoxShape.rectangle,
    );

    return TableCalendar<CalendarSessionEntity>(
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      calendarFormat: CalendarFormat.week,
      availableCalendarFormats: const {
        CalendarFormat.week: 'Week',
      },
      startingDayOfWeek: StartingDayOfWeek.monday,
      eventLoader: (day) => sessionsByDay[_dayKey(day)] ?? const [],
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        weekendTextStyle: dayStyle,
        holidayTextStyle: dayStyle,
        defaultTextStyle: dayStyle,
        todayTextStyle: dayStyle,
        selectedTextStyle:
            _dayTextStyle(context, colorScheme.secondaryContainer),
        selectedDecoration: noDecoration,
        todayDecoration: noDecoration,
        defaultDecoration: noDecoration,
        weekendDecoration: noDecoration,
        holidayDecoration: noDecoration,
        cellMargin: const EdgeInsets.all(AppSpacing.xs),
        // One dot per trained day, however many sessions it holds.
        markersMaxCount: 1,
        markerSize: AppSpacing.sm,
        markerDecoration: BoxDecoration(
          color: colorScheme.primary,
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        leftChevronIcon: Icon(
          Icons.chevron_left,
          color: colorScheme.primary,
          size: AppIconSizes.medium,
        ),
        rightChevronIcon: Icon(
          Icons.chevron_right,
          color: colorScheme.primary,
          size: AppIconSizes.medium,
        ),
        titleTextStyle:
            (Theme.of(context).textTheme.titleMedium ?? const TextStyle())
                .copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
          fontSize: AppFontSizes.profileSubtitle,
        ),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: dayStyle,
        weekendStyle: dayStyle,
      ),
      onDaySelected: (selectedDay, focusedDay) {
        if (!mounted) return;
        try {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        } catch (e) {
          _handleCalendarError();
        }
      },
      onPageChanged: (focusedDay) {
        if (!mounted) return;
        try {
          setState(() => _focusedDay = focusedDay);
        } catch (e) {
          _handleCalendarError();
        }
      },
    );
  }
}
