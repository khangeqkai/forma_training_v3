import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../training_session_strings.dart';
import 'marquee_text_widget.dart';
import 'training_profile_card_details.dart';
import 'training_profile_card_header.dart';
import 'training_profile_card_start_button.dart';

class TrainingProfileCard extends ConsumerStatefulWidget {
  final TrainingProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;

  /// Start was tapped and the workout is getting ready.
  final bool isStarting;

  const TrainingProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
    this.onCopy,
    this.onDelete,
    this.isStarting = false,
  });

  @override
  ConsumerState<TrainingProfileCard> createState() => _TrainingProfileCardState();
}

class _TrainingProfileCardState extends ConsumerState<TrainingProfileCard>
    with SingleTickerProviderStateMixin {
  // Width bounds of an expanded card; on the 8-point grid.
  static const double _expandedMinWidth = 296;
  static const double _expandedMaxWidth = 400;

  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (context, child) {
        return Container(
          constraints: _isExpanded
              ? const BoxConstraints(
                  minWidth: _expandedMinWidth,
                  maxWidth: _expandedMaxWidth,
                )
              : null,
          child: GlassCard(
            width: double.infinity,
            height: _isExpanded
                ? null
                : (ResponsiveUtils.isSmallMobile(context)
                    ? AppComponentHeights.trainingCardSmall
                    : AppComponentHeights.trainingCardStandard),
            borderRadius: ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.lg),
            onTap: _toggleExpansion,
            child: _isExpanded
                ? _buildExpandedCard(context)
                : _buildCollapsedCard(context),
          ),
        );
      },
    );
  }

  Widget _buildCollapsedCard(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final device = deviceState.devices.where((d) => d.id == widget.profile.deviceId).firstOrNull;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.isMobile(context)
            ? AppSpacing.lg
            : AppSpacing.xl,
        vertical: ResponsiveUtils.isMobile(context)
            ? AppSpacing.md
            : AppSpacing.lg,
      ),
      child: Row(
        children: [
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AutoScrollingText(
                        text: widget.profile.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  TrainingSessionStrings.profileSummary(
                    sets: widget.profile.setCount,
                    reps: widget.profile.workRepCount,
                    duration: widget.profile.formattedTotalDuration,
                    device:
                        device?.nickname ?? TrainingSessionStrings.unknownDevice,
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedCard(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final device = deviceState.devices.where((d) => d.id == widget.profile.deviceId).firstOrNull;
    // Check if profile is orphaned (device missing)
    final isOrphaned =
        !deviceState.devices.any((d) => d.id == widget.profile.deviceId);
    final sectionGap =
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md));

    return Padding(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TrainingProfileCardHeader(name: widget.profile.name),
          sectionGap,

          // Profile details section
          TrainingProfileCardDetails(profile: widget.profile, device: device),
          sectionGap,

          // Sets breakdown section
          TrainingProfileCardSetsBreakdown(profile: widget.profile),
          sectionGap,
          TrainingProfileCardStartButton(
            isOrphaned: isOrphaned,
            isStarting: widget.isStarting,
            onTap: widget.onTap,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          TrainingProfileCardActions(
            onEdit: widget.onEdit,
            onCopy: widget.onCopy,
            onDelete: widget.onDelete,
          ),
        ],
      ),
    );
  }
}
