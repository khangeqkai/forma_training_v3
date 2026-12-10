import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_strings.dart';
import '../providers/first_sync_provider.dart';
import '../services/local_sync_status.dart';
import '../theme/app_theme.dart';

/// Before this device's first download an empty read means "not here yet",
/// not "none". Shows a downloading notice in place of [child] until the
/// first sync is done.
///
/// For an error state pass [error]: only [LocalSyncStatus.notSyncedYet] is
/// replaced by the notice; any other error shows at once.
class FirstSyncGate extends ConsumerWidget {
  const FirstSyncGate({
    super.key,
    required this.child,
    this.compact = false,
    this.error,
  });

  /// The error [child] shows, when it is an error state.
  final Object? error;

  /// What to show once the data has downloaded (an empty or error state).
  final Widget child;

  /// A small spinner and one line, for cards; otherwise a full-page notice.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final err = error;
    if (err != null && !LocalSyncStatus.isNotSyncedYet(err)) return child;
    if (ref.watch(firstSyncProvider)) return child;
    return FirstSyncNotice(compact: compact);
  }
}

/// "Downloading your sessions" with a spinner.
class FirstSyncNotice extends StatelessWidget {
  const FirstSyncNotice({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final spinner = SizedBox.square(
      dimension: compact ? AppIconSizes.md : AppIconSizes.xl,
      child: const CircularProgressIndicator(),
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          spinner,
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(
                  context, compact ? AppSpacing.sm : AppSpacing.md)),
          Text(
            AppStrings.downloadingSessions,
            style: (compact ? textTheme.bodySmall : textTheme.titleLarge)
                ?.copyWith(
              color: colorScheme.primary,
              fontWeight: compact ? null : FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          if (!compact) ...[
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              AppStrings.downloadingSessionsDetail,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x70),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
