import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../domain/entities/home_widget_entity.dart';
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
import '../home_strings.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';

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

    // Initial battery refresh. The best max pull card loads itself when its
    // controller is built; a second load from here raced its device setup.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshBatteryIfConnected();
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

    // Keeps the previous order while it reloads (after a reorder), so the
    // cards never jump through the default order.
    final widgets = widgetsAsync.valueOrNull;
    if (widgets == null) {
      if (widgetsAsync.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                HomeStrings.failedToLoadWidgetOrder,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              AppSizedBox.heightMd,
              TextButton(
                onPressed: () => ref.invalidate(homeWidgetsProvider),
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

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
              SnackBarService.showError(context, HomeStrings.failedToSaveWidgetOrder);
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

          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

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
              HomeStrings.welcomeBack,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
          HomeStrings.welcomeBack,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        if (userName.isNotEmpty)
          Text(
            userName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
