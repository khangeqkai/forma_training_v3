import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/colors.dart';
import '../../../constants/gesture_profiles.dart';

class GestureProfileSelectorCard extends ConsumerStatefulWidget {
  final bool hasConnectedDevice;
  final bool isOperating;
  final GestureProfile? currentProfile;
  final VoidCallback? onProfileChanged;

  const GestureProfileSelectorCard({
    super.key,
    required this.hasConnectedDevice,
    required this.isOperating,
    this.currentProfile,
    this.onProfileChanged,
  });

  @override
  ConsumerState<GestureProfileSelectorCard> createState() =>
      _GestureProfileSelectorCardState();
}

class _GestureProfileSelectorCardState extends ConsumerState<GestureProfileSelectorCard> {
  GestureProfile _selectedProfile = GestureProfiles.defaultProfile;
  bool _gestureEnabled = true;

  @override
  void initState() {
    super.initState();
    if (widget.currentProfile != null) {
      _selectedProfile = widget.currentProfile!;
    }
  }

  @override
  void didUpdateWidget(GestureProfileSelectorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentProfile != null && widget.currentProfile != oldWidget.currentProfile) {
      setState(() {
        _selectedProfile = widget.currentProfile!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, 16),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 16),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with gesture toggle
                _buildHeader(context),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Profile selector
                if (_gestureEnabled) ...[
                  _buildProfileDropdown(context),
                  
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                  // Apply button
                  _buildApplyButton(context),
                ] else
                  _buildDisabledMessage(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.gesture,
          color: Theme.of(context).colorScheme.primary,
          size: ResponsiveUtils.responsiveIconSize(context, 24),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Expanded(
          child: Text(
            'Gesture Sensitivity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
        Switch(
          value: _gestureEnabled,
          onChanged: widget.hasConnectedDevice && !widget.isOperating
              ? (value) => setState(() => _gestureEnabled = value)
              : null,
        ),
      ],
    );
  }

  Widget _buildProfileDropdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sensitivity Level',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                     ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        DropdownButtonFormField<GestureProfile>(
          value: _selectedProfile,
          onChanged: widget.hasConnectedDevice && !widget.isOperating
              ? (profile) => setState(() => _selectedProfile = profile!)
              : null,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            contentPadding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
          ),
          items: GestureProfiles.all.map((profile) {
            return DropdownMenuItem<GestureProfile>(
              value: profile,
              child: Text(
                profile.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                           ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }


  Widget _buildApplyButton(BuildContext context) {
    final canApply = widget.hasConnectedDevice && !widget.isOperating;
    
    return SizedBox(
      width: double.infinity,
      height: ResponsiveUtils.responsiveSpacing(context, 48),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, 12),
            ),
            onTap: canApply ? _applyProfile : null,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.gesture,
                    size: ResponsiveUtils.responsiveIconSize(context, 16),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                  Text(
                    'Apply ${_selectedProfile.name} Profile',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                               ResponsiveUtils.responsiveFontScale(context),
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDisabledMessage(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, 12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: ResponsiveUtils.responsiveIconSize(context, 20),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              'Gesture detection is disabled. Enable it above to configure sensitivity.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                         ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyProfile() {
    // TODO: Implement profile application via BLE
    // Write the gesture configuration to the device
    final config = _selectedProfile.toConfigMap();
    config['enabled'] = _gestureEnabled;
    
    // For now, just call the callback
    widget.onProfileChanged?.call();
    
    // Show confirmation
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Applied ${_selectedProfile.name} profile'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}