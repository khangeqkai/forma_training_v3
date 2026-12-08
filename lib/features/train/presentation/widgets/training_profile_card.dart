import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import 'marquee_text_widget.dart';

class TrainingProfileCard extends ConsumerStatefulWidget {
  final TrainingProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;

  const TrainingProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
    this.onCopy,
    this.onDelete,
  });

  @override
  ConsumerState<TrainingProfileCard> createState() => _TrainingProfileCardState();
}

class _TrainingProfileCardState extends ConsumerState<TrainingProfileCard>
    with SingleTickerProviderStateMixin {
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
          constraints: _isExpanded ? const BoxConstraints(
            minWidth: 300,
            maxWidth: 400,
          ) : null,
          child: SizedBox(
            height: _isExpanded
                ? null
                : (ResponsiveUtils.isSmallMobile(context)
                    ? AppComponentHeights.trainingCardSmall
                    : AppComponentHeights.trainingCardStandard),
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      width: 0.5,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _toggleExpansion,
                      borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
                      child: _isExpanded
                          ? _buildExpandedCard(context)
                          : _buildCollapsedCard(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.profile.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Show edit, copy, and delete buttons
        if (widget.onCopy != null || widget.onEdit != null || widget.onDelete != null) ...[
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Row(
            children: [
              // Edit button
              if (widget.onEdit != null) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onEdit,
                    onTapDown: (_) {}, // Prevent event bubbling
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      width: ResponsiveUtils.responsiveIconSize(context, 56),
                      height: ResponsiveUtils.responsiveIconSize(context, 56),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                      ),
                    ),
                  ),
                ),
              ],

              // Copy button
              if (widget.onCopy != null) ...[
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      widget.onCopy?.call();
                    },
                    onTapDown: (_) {}, // Prevent event bubbling
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      width: ResponsiveUtils.responsiveIconSize(context, 56),
                      height: ResponsiveUtils.responsiveIconSize(context, 56),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.content_copy,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                      ),
                    ),
                  ),
                ),
              ],

              // Delete button
              if (widget.onDelete != null) ...[
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      widget.onDelete?.call();
                    },
                    onTapDown: (_) {}, // Prevent event bubbling
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      width: ResponsiveUtils.responsiveIconSize(context, 56),
                      height: ResponsiveUtils.responsiveIconSize(context, 56),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStartButton(BuildContext context) {
    // Check if profile is orphaned (device missing)
    final isOrphaned = _isProfileOrphaned(context);
    final isEnabled = widget.onTap != null && !isOrphaned;

    return Column(
      children: [
        // Show device missing warning if profile is orphaned
        if (isOrphaned) ...[
          _buildDeviceMissingWarning(context),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ],

        Container(
          width: double.infinity,
          height: ResponsiveUtils.isSmallMobile(context)
              ? AppComponentHeights.buttonMedium
              : AppComponentHeights.buttonLarge,
          decoration: BoxDecoration(
            gradient: isEnabled
                ? LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.8),
                      Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
            ),
            boxShadow: isEnabled ? [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ] : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled ? () {
                widget.onTap?.call();
              } : null,
              onTapDown: isEnabled ? (_) {} : null, // Prevent event bubbling
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isOrphaned ? Icons.warning_rounded : Icons.flash_on_rounded,
                      color: isEnabled
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Text(
                      isOrphaned ? 'Select Device' : 'Start Training',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isEnabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Check if the profile is orphaned (device missing)
  bool _isProfileOrphaned(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    return !deviceState.devices.any((d) => d.id == widget.profile.deviceId);
  }

  /// Build device missing warning banner
  Widget _buildDeviceMissingWarning(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: Theme.of(context).colorScheme.onErrorContainer,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.small),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              'Device missing - Select a device to continue',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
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
                            .headlineSmall
                            ?.copyWith(
                              fontSize:
                                  (ResponsiveUtils.isSmallMobile(context)
                                          ? 22
                                          : 25) *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                              color: Theme.of(context).colorScheme.primary,
                              height: 1.0,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${widget.profile.setCount} sets • ${widget.profile.workRepCount} reps • ${widget.profile.formattedTotalDuration} • ${device?.nickname ?? 'Unknown Device'}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                        fontSize:
                            (ResponsiveUtils.isSmallMobile(context)
                                    ? 11
                                    : 12) *
                                ResponsiveUtils.responsiveFontScale(
                                    context),
                        color: Theme.of(context).colorScheme.primary,
                        height: 1.2,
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

    return Padding(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Profile details section
          _buildDetailsSection(context, device),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Sets breakdown section
          _buildRepetitionsSection(context),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          _buildStartButton(context),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, device) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(context, 'Device', device?.nickname ?? 'Unknown Device'),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          _buildDetailRow(context, 'Target Power', _formatTargetPowerMode(widget.profile.targetPowerMode)),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          _buildDetailRow(context, 'Sets', '${widget.profile.setCount}'),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          _buildDetailRow(context, 'Work Reps', '${widget.profile.workRepCount}'),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          _buildDetailRow(context, 'Total Duration', widget.profile.formattedTotalDuration),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
            height: GridTypography.height13,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
            height: GridTypography.height13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRepetitionsSection(BuildContext context) {
    // Count work reps for each set
    final setsBreakdown = widget.profile.sets.asMap().entries.map((entry) {
      final setIndex = entry.key;
      final set = entry.value;
      final workReps = set.repetitions.where((r) => r.type != RepetitionType.rest).length;
      return MapEntry(setIndex, workReps);
    }).toList();

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sets Breakdown',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          ...setsBreakdown.take(5).map((entry) => Padding(
            padding: EdgeInsets.only(bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
            child: _buildSetBreakdownRow(context, entry.key + 1, entry.value),
          )),
          if (widget.profile.setCount > 5)
            Text(
              '+ ${widget.profile.setCount - 5} more sets',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height11,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSetBreakdownRow(BuildContext context, int setNumber, int workReps) {
    final set = widget.profile.sets[setNumber - 1];
    final setDuration = RepetitionFormatService.formatTotalDuration(
      RepetitionFormatService.calculateTotalDuration(set.repetitions)
    );

    return Row(
      children: [
        Container(
          width: ResponsiveUtils.responsiveIconSize(context, 32),
          height: ResponsiveUtils.responsiveIconSize(context, 32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '$setNumber',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Expanded(
          child: Text(
            '$workReps work reps',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
              fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height12,
            ),
          ),
        ),
        Text(
          setDuration,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
            fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
            height: GridTypography.height12,
          ),
        ),
      ],
    );
  }

  String _formatTargetPowerMode(TargetPowerMode mode) {
    switch (mode) {
      case TargetPowerMode.percentMaxPull:
        return '% Max Pull';
      case TargetPowerMode.percentTodaysMaxPull:
        return '% Today\'s Max';
      case TargetPowerMode.manual:
        return 'Manual (kg)';
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
