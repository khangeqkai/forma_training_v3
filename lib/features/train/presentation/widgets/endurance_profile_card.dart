import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/constants/training_icon_constants.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import 'marquee_text_widget.dart';
import 'endurance_profile_card_sections.dart';

class EnduranceProfileCard extends ConsumerStatefulWidget {
  final EnduranceProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;

  const EnduranceProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
    this.onCopy,
    this.onDelete,
  });

  @override
  ConsumerState<EnduranceProfileCard> createState() => _EnduranceProfileCardState();
}

class _EnduranceProfileCardState extends ConsumerState<EnduranceProfileCard>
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
        // Profile icon (if exists)
        if (widget.profile.iconName != null && widget.profile.iconName!.isNotEmpty) ...[
          Container(
            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
            height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
              ),
            ),
            child: Icon(
              TrainingIcons.getIcon(widget.profile.iconName)!,
              color: Theme.of(context).colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.profile.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Show edit and delete buttons for non-default profiles, copy button for all profiles
        if (widget.onCopy != null || (!widget.profile.isDefault && (widget.onEdit != null || widget.onDelete != null))) ...[
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Row(
            children: [
              // Edit button (only for non-default profiles)
              if (widget.onEdit != null && !widget.profile.isDefault) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      widget.onEdit?.call();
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
    
    // Check if training is starting (loading state)
    final trainingState = ref.watch(trainingModeControllerProvider);
    final isStarting = trainingState.isStarting;
    
    final isEnabled = widget.onTap != null && !isOrphaned && !isStarting;
    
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
                    // Show loading spinner when starting, otherwise show appropriate icon
                    if (isStarting) ...[
                      SizedBox(
                        width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                        height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ] else ...[
                      Icon(
                        isOrphaned ? Icons.warning_rounded : Icons.flash_on_rounded,
                        color: isEnabled 
                            ? Theme.of(context).colorScheme.primary 
                            : Theme.of(context).colorScheme.outline,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                      ),
                    ],
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Text(
                      isStarting 
                          ? 'Starting...'
                          : isOrphaned 
                              ? 'Select Device' 
                              : 'Start Training',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isEnabled || isStarting
                            ? Theme.of(context).colorScheme.primary 
                            : Theme.of(context).colorScheme.outline,
                        fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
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

  /// Check if the profile is orphaned (device missing for all modes)
  bool _isProfileOrphaned(BuildContext context) {
    // If profile has a preferred device, check if it's still available
    if (widget.profile.preferredDeviceId != null) {
      final deviceState = ref.watch(trainingDeviceControllerProvider);
      return !deviceState.devices.any((d) => d.id == widget.profile.preferredDeviceId);
    }
    
    // For default profile without preferred device, check if any default device exists
    if (widget.profile.isDefault) {
      final deviceState = ref.watch(trainingDeviceControllerProvider);
      return !deviceState.devices.any((d) => d.id == '00000000-0000-0000-0000-000000000001');
    }
    
    // Custom profile without device is orphaned
    return true;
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
                fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsedCard(BuildContext context) {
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
          // Text content (now taking full width)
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
                  '${widget.profile.sets} sets • ${widget.profile.workDurationSeconds}s holds',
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
          
          // Training icon (moved from left to right) - only show if profile has an icon
          if (widget.profile.iconName != null && widget.profile.iconName!.isNotEmpty) ...[
            SizedBox(
              width: ResponsiveUtils.isMobile(context)
                  ? AppSpacing.md
                  : AppSpacing.lg),
            SizedBox(
              width: 16,
              height: 16,
              child: Icon(
                TrainingIcons.getIcon(widget.profile.iconName)!,
                color: Theme.of(context).colorScheme.primary,
                size: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandedCard(BuildContext context) {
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
          EnduranceSetsAndRepsSection(profile: widget.profile),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          EnduranceProfileDetailsSection(profile: widget.profile),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          _buildStartButton(context),
        ],
      ),
    );
  }

}