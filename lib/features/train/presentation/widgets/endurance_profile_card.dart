import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/constants/training_icon_constants.dart';
import 'marquee_text_widget.dart';
import 'endurance_profile_card_sections.dart';

class EnduranceProfileCard extends ConsumerStatefulWidget {
  final EnduranceProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const EnduranceProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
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
        // Collapse button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _toggleExpansion,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
              height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                ),
              ),
              child: Icon(
                Icons.keyboard_arrow_up,
                color: Theme.of(context).colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
              ),
            ),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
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
        // Show edit and delete buttons for non-default profiles
        if (!widget.profile.isDefault && (widget.onEdit != null || widget.onDelete != null)) ...[
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Row(
            children: [
              // Edit button
              if (widget.onEdit != null) ...[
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
                      width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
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
                      width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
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

  /// Check if the profile is orphaned (device missing for percentage modes)
  bool _isProfileOrphaned(BuildContext context) {
    // For manual mode, no device is needed
    if (widget.profile.powerMode == PowerMode.manual) {
      return false;
    }
    
    // For percentage modes, need a valid device
    return widget.profile.preferredDeviceId == null;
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

  /// Build profile icon with placeholder when no icon selected
  Widget _buildProfileIcon(BuildContext context) {
    final selectedIcon = TrainingIcons.getIcon(widget.profile.iconName);
    
    if (selectedIcon != null) {
      return Icon(
        selectedIcon,
        color: Theme.of(context).colorScheme.primary,
        size: ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
      );
    } else {
      // Show placeholder when no icon selected
      return Container(
        width: ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
        height: ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          size: ResponsiveUtils.isSmallMobile(context) ? 12 : 14,
        ),
      );
    }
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