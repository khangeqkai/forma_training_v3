import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../train/domain/entities/session_rating_entity.dart';
import '../../domain/entities/session_filter_entity.dart';
import '../analytics_strings.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../controllers/session_filter_controller.dart';

/// The Analytics filter row: one removable chip per filter set in the filter
/// dialog (so it is never hidden behind the filter button), then the session
/// type chips. Chips take their look from the theme's `chipTheme`.
class SessionFilterChips extends ConsumerWidget {
  const SessionFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(sessionFilterControllerProvider);
    final controller = ref.read(sessionFilterControllerProvider.notifier);
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);

    // Like applying the filter dialog: the max pull list reads the filter
    // only when it loads, so it loads again (training sessions watch it).
    void clear(void Function() clearFilter) {
      clearFilter();
      ref.read(paginatedSessionsControllerProvider.notifier).loadInitialSessions();
    }

    final chips = <Widget>[
      if (filter.startDate != null || filter.endDate != null)
        _ActiveFilterChip(
          label: AnalyticsStrings.dateRangeChip(
            filter.startDate,
            filter.endDate,
            currentYear: DateTime.now().year,
          ),
          onDeleted: () => clear(controller.clearDateFilter),
        ),
      if (filter.sessionRating != null)
        _ActiveFilterChip(
          label: _ratingName(filter.sessionRating!),
          onDeleted: () => clear(controller.clearRatingFilter),
        ),
      if (filter.deviceId != null)
        _ActiveFilterChip(
          label: _deviceName(filter),
          onDeleted: () => clear(controller.clearDeviceFilter),
        ),
      for (final type in SessionType.values)
        FilterChip(
          label: Text(type.displayName),
          selected: filter.sessionType == type,
          onSelected: (selected) {
            if (selected) controller.updateSessionType(type);
          },
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final chip in chips)
            Padding(
              padding: EdgeInsets.only(right: gap),
              child: chip,
            ),
        ],
      ),
    );
  }

  static String _ratingName(String value) {
    final rating = SessionRating.allRatings
        .where((rating) => rating.value == value)
        .firstOrNull;
    if (rating == null) {
      throw StateError('Unknown session rating in the filter: $value');
    }
    return rating.displayName;
  }

  static String _deviceName(SessionFilterEntity filter) {
    final name = filter.deviceName;
    if (name == null) {
      throw StateError(
          'The device filter ${filter.deviceId} has no device name');
    }
    return name;
  }
}

/// A filter set in the filter dialog, shown selected, with a button that
/// clears it.
class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onDeleted});

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      selected: true,
      onDeleted: onDeleted,
      deleteButtonTooltipMessage: AnalyticsStrings.removeFilter,
    );
  }
}
