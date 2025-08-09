import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';

class MaxPullSessionsCard extends ConsumerWidget {
  final VoidCallback? onTap;

  const MaxPullSessionsCard({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(maxPullSessionsProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
        child: Padding(
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: ResponsiveUtils.responsiveIconSize(context, 24),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  Text(
                    'Max Pull Sessions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: ResponsiveUtils.responsiveIconSize(context, 16),
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                ],
              ),
              
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              
              // Content
              sessionsAsync.when(
                data: (sessions) => _buildContent(context, sessions),
                loading: () => _buildLoading(context),
                error: (error, stack) => _buildError(context, error.toString()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<MaxPullSessionEntity> sessions) {
    if (sessions.isEmpty) {
      return _buildEmptyState(context);
    }

    // Calculate statistics
    final totalSessions = sessions.length;
    final maxLeftPull = sessions.map((s) => s.maxPullLeft).reduce((a, b) => a > b ? a : b);
    final maxRightPull = sessions.map((s) => s.maxPullRight).reduce((a, b) => a > b ? a : b);
    final avgLeftPull = sessions.map((s) => s.maxPullLeft).reduce((a, b) => a + b) / sessions.length;
    final avgRightPull = sessions.map((s) => s.maxPullRight).reduce((a, b) => a + b) / sessions.length;
    
    // Count sessions with temporal data
    final sessionsWithData = sessions.where((s) => s.temporalDataBlob != null).length;

    return Column(
      children: [
        // Statistics Row 1
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                'Total Sessions',
                totalSessions.toString(),
                Icons.assessment,
              ),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Expanded(
              child: _buildStatItem(
                context,
                'With Data',
                sessionsWithData.toString(),
                Icons.show_chart,
              ),
            ),
          ],
        ),
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Statistics Row 2
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                'Max Left',
                '${maxLeftPull.toStringAsFixed(1)}kg',
                Icons.trending_up,
              ),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Expanded(
              child: _buildStatItem(
                context,
                'Max Right',
                '${maxRightPull.toStringAsFixed(1)}kg',
                Icons.trending_up,
              ),
            ),
          ],
        ),
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Statistics Row 3
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                'Avg Left',
                '${avgLeftPull.toStringAsFixed(1)}kg',
                Icons.timeline,
              ),
            ),
            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Expanded(
              child: _buildStatItem(
                context,
                'Avg Right',
                '${avgRightPull.toStringAsFixed(1)}kg',
                Icons.timeline,
              ),
            ),
          ],
        ),
        
        if (sessionsWithData > 0) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.analytics,
                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Text(
                  'Tap to view detailed force curves',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: ResponsiveUtils.responsiveIconSize(context, 16),
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: ResponsiveUtils.responsiveSpacing(context, 60),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        Text(
          'Loading session data...',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Column(
      children: [
        Icon(
          Icons.error_outline,
          size: ResponsiveUtils.responsiveIconSize(context, 32),
          color: Theme.of(context).colorScheme.error,
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Text(
          'Error loading sessions',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.fitness_center_outlined,
          size: ResponsiveUtils.responsiveIconSize(context, 40),
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Text(
          'No max pull sessions yet',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          'Complete a training session to see analytics',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}