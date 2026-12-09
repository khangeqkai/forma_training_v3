import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../domain/entities/home_widget_entity.dart';
import '../controllers/best_max_pull_controller.dart';
import '../controllers/home_widget_controller.dart';
import '../providers/home_widget_providers.dart';
import '../widgets/best_max_pull_widgets_row.dart';
import '../widgets/home_week_calendar.dart';
import '../widgets/max_pull_chart_widget.dart';
import '../widgets/profile_avatar_button.dart';
import '../widgets/session_rating_chart_widget.dart';
import '../widgets/device_usage_chart_widget.dart';
import '../widgets/effort_signal_card_widget.dart';
import '../widgets/hand_gap_card_widget.dart';
import '../widgets/training_load_card_widget.dart';
import '../../../../core/theme/bottom_bar_geometry.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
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
    debugPrint('[HomePage] Loading best max pull data');
    // Load all-time best stats (no date filter)
    ref
        .read(bestMaxPullControllerProvider.notifier)
        .loadBestStats(upToDate: null);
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
                horizontal: ResponsiveUtils.responsiveSpacing(
                    context, AppSpacing.pageContent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.pageContent)),

                  // Header section with welcome and pair device button
                  _buildHeaderSection(context),

                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),

                  // Calendar section
                  const HomeWeekCalendar(),
                ],
              ),
            ),

            // Scrollable content section with drag and drop
            Expanded(
              child: _buildReorderableWidgets(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReorderableWidgets(BuildContext context) {
    final widgetsAsync = ref.watch(homeWidgetsProvider);

    // Get widgets, fallback to default if loading or error
    final widgets = widgetsAsync.maybeWhen(
      data: (w) => w,
      orElse: () => HomeWidgetEntity.defaultWidgets,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal:
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
      ),
      child: ReorderableListWrapper<HomeWidgetEntity>(
        items: widgets,
        onReorder: (oldIndex, newIndex) async {
          final success = await ref
              .read(homeWidgetControllerProvider.notifier)
              .reorderWidgets(widgets, oldIndex, newIndex);

          if (success) {
            ref.invalidate(homeWidgetsProvider);
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Failed to save widget order'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          }
        },
        itemBuilder: (context, widget, index) {
          return _buildWidgetByType(
            key: ValueKey(widget.id),
            context: context,
            widgetId: widget.id,
          );
        },
        itemPadding: (context, index) => EdgeInsets.only(
          top: index == 0
              ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
              : 0,
          bottom: index < widgets.length - 1
              ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
              : BottomBarGeometry.of(context).contentClearance,
        ),
      ),
    );
  }

  Widget _buildWidgetByType({
    required Key key,
    required BuildContext context,
    required String widgetId,
  }) {
    switch (widgetId) {
      case 'best_max_pull':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const BestMaxPullWidgetsRow(
            selectedDate: null, // Show all-time high, not filtered by date
          ),
        );
      case 'max_pull_chart':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const MaxPullChartWidget(),
        );
      case 'session_rating_chart':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const SessionRatingChartWidget(),
        );
      case 'device_usage_chart':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const DeviceUsageChartWidget(),
        );
      case 'hand_gap':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const HandGapCardWidget(),
        );
      case 'training_load':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const TrainingLoadCardWidget(),
        );
      case 'effort_signal':
        return Padding(
          key: key,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: const EffortSignalCardWidget(),
        );
      default:
        return Container(key: key);
    }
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

          SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          const ProfileAvatarButton(),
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
                    fontSize:
                        Theme.of(context).textTheme.headlineSmall!.fontSize! *
                            ResponsiveUtils.responsiveFontScale(context),
                    height: 1.0,
                  ),
            ),
          ),
          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
          const PairDeviceButton(),
          SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          const ProfileAvatarButton(),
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
                fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
                height: 1.0,
              ),
        ),
        if (userName.isNotEmpty)
          Text(
            userName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize:
                      Theme.of(context).textTheme.headlineSmall!.fontSize! *
                          ResponsiveUtils.responsiveFontScale(context),
                  height: 1.0,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
