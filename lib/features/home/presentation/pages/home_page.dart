import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../domain/entities/home_widget_entity.dart';
import '../controllers/home_widget_controller.dart';
import '../providers/home_widget_providers.dart';
import '../providers/training_insight_providers.dart';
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
import '../../../stats/presentation/pages/your_numbers_page.dart';
import '../../../stats/presentation/providers/stats_providers.dart';
import '../../../stats/presentation/widgets/all_time_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  /// The card order after a drag, shown while it saves and after: the
  /// stored order reloads behind it.
  List<HomeWidgetEntity>? _shownOrder;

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
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageContent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                      height: AppSpacing.pageContent),

                  // Header section with welcome and pair device button
                  _buildHeaderSection(context),

                  const SizedBox(
                      height: AppSpacing.md),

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
    final widgets = _shownOrder ?? widgetsAsync.valueOrNull;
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
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () => ref.invalidate(homeWidgetsProvider),
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        );
      }
      return _buildCardOrderPlaceholder(context);
    }

    // A card with nothing to say right now keeps its place in the saved
    // order but is not shown.
    final shown = widgets.where(_hasSomethingToShow).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            AppSpacing.pageContent,
      ),
      child: ReorderableListWrapper<HomeWidgetEntity>(
        items: shown,
        onReorder: (oldIndex, newIndex) async {
          final controller = ref.read(homeWidgetControllerProvider.notifier);
          final reordered = _withHiddenCards(
              widgets, controller.moved(shown, oldIndex, newIndex));
          // Shown at once: the list drops the card where the user let go,
          // and the next drag counts from this order.
          setState(() => _shownOrder = reordered);

          final saved = await controller.saveOrder(reordered);
          if (!mounted) return;
          if (!saved) {
            // Back to the stored order, and the user is told the move
            // was not kept.
            setState(() => _shownOrder = null);
            SnackBarService.showError(this.context, HomeStrings.failedToSaveWidgetOrder);
          }
          ref.invalidate(homeWidgetsProvider);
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
              ? AppSpacing.md
              : 0,
          bottom: index < shown.length - 1
              ? AppSpacing.md
              : BottomBarGeometry.of(context).contentClearance,
        ),
      ),
    );
  }

  /// What the page shows while the card order loads: a few card-shaped
  /// placeholders (a hero card, a chart card), so the cards arrive in place.
  Widget _buildCardOrderPlaceholder(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageContent,
        AppSpacing.md,
        AppSpacing.pageContent,
        BottomBarGeometry.of(context).contentClearance,
      ),
      children: const [
        InsightCard(child: InsightPlaceholder.handBoxes()),
        SizedBox(height: AppSpacing.md),
        InsightCard(child: InsightPlaceholder.hero()),
      ],
    );
  }

  /// Effort vs result shows only with a signal, and All time only once
  /// there is training to add up, or either with an error to report;
  /// "nothing to flag" is not worth a card.
  bool _hasSomethingToShow(HomeWidgetEntity widget) {
    switch (widget.id) {
      case 'effort_signal':
        final signal = ref.watch(effortSignalProvider);
        return signal.hasError || signal.valueOrNull != null;
      case 'all_time':
        final totals = ref.watch(lifetimeTotalsProvider);
        return totals.hasError || (totals.valueOrNull?.hasTraining ?? false);
      default:
        return true;
    }
  }

  /// [all] with its shown cards in [shownOrder] and hidden cards kept at
  /// their own places, numbered for saving.
  List<HomeWidgetEntity> _withHiddenCards(
    List<HomeWidgetEntity> all,
    List<HomeWidgetEntity> shownOrder,
  ) {
    final shownIds = shownOrder.map((widget) => widget.id).toSet();
    final next = shownOrder.iterator;
    final merged = [
      for (final widget in all)
        if (shownIds.contains(widget.id)) (next..moveNext()).current else widget,
    ];
    return [
      for (final (index, widget) in merged.indexed) widget.withOrder(index),
    ];
  }

  /// One Home card. Cards sit on the same edge as the header above them.
  Widget _buildWidgetByType({
    required Key key,
    required BuildContext context,
    required String widgetId,
  }) {
    final Widget card = switch (widgetId) {
      'best_max_pull' => const BestMaxPullWidgetsRow(),
      'max_pull_chart' => const MaxPullChartWidget(),
      'session_rating_chart' => const SessionRatingChartWidget(),
      'device_usage_chart' => const DeviceUsageChartWidget(),
      'hand_gap' => const HandGapCardWidget(),
      'training_load' => const TrainingLoadCardWidget(),
      'effort_signal' => const EffortSignalCardWidget(),
      'all_time' => AllTimeCard(
          teaser: true,
          onTap: () => YourNumbersPage.open(context),
        ),
      _ => throw StateError('Unknown Home card: $widgetId'),
    };
    return KeyedSubtree(key: key, child: card);
  }

  Widget _buildHeaderSection(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final username = profileState.profile?.username;

    return Row(
      children: [
        Expanded(
          child: Text(
            username == null || username.isEmpty
                ? HomeStrings.welcomeBack
                : HomeStrings.welcomeBackName(username),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(
            width: AppSpacing.sm),
        const PairDeviceButton(),
        const SizedBox(
            width: AppSpacing.sm),
        const ProfileAvatarButton(),
      ],
    );
  }
}
