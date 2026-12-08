import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/constants/training_icon_constants.dart';

class TrainingIconSelectorWidget extends StatelessWidget {
  final String selectedIconName;
  final Function(String) onIconSelected;
  final String title;

  const TrainingIconSelectorWidget({
    super.key,
    required this.selectedIconName,
    required this.onIconSelected,
    this.title = 'Select Icon',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
            height: GridTypography.height16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Currently selected icon preview
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                  ),
                ),
                child: Icon(
                  TrainingIcons.getIcon(selectedIconName),
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Selection',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                        fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selectedIconName.replaceAll('_', ' ').toUpperCase(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Remove icon button (only show if an icon is selected)
        if (selectedIconName.isNotEmpty) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => onIconSelected(''),
              icon: const Icon(Icons.clear),
              label: const Text('Remove Icon'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
                foregroundColor: Theme.of(context).colorScheme.primary,
                elevation: 0,
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
          ),
        ],
        
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        
        // Icon categories
        _buildIconCategories(context),
      ],
    );
  }

  Widget _buildIconCategories(BuildContext context) {
    final categories = TrainingIcons.categorizedIcons;
    
    return Column(
      children: categories.entries.map((category) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category title
            Padding(
              padding: EdgeInsets.only(
                bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              ),
              child: Text(
                category.key,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            
            // Icon grid for this category
            _buildIconGrid(context, category.value),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildIconGrid(BuildContext context, List<String> iconNames) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveUtils.isMobile(context) ? 6 : 8,
        crossAxisSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        mainAxisSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        childAspectRatio: 1.0,
      ),
      itemCount: iconNames.length,
      itemBuilder: (context, index) {
        final iconName = iconNames[index];
        final isSelected = iconName == selectedIconName;
        
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onIconSelected(iconName),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                ),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)
                      : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: Icon(
                  TrainingIcons.getIcon(iconName),
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  /// Show bottom sheet for icon selection
  static Future<void> showBottomSheet(
    BuildContext context, {
    required String selectedIconName,
    required Function(String) onIconSelected,
    String title = 'Select Training Icon',
  }) async {
    final result = await TrainingIconSelectorBottomSheet.show(
      context,
      selectedIconName: selectedIconName,
      title: title,
    );
    
    if (result != null) {
      onIconSelected(result);
    }
  }
}

/// Modal bottom sheet version for compact selection
class TrainingIconSelectorBottomSheet extends StatelessWidget {
  final String selectedIconName;
  final Function(String) onIconSelected;
  final String title;

  const TrainingIconSelectorBottomSheet({
    super.key,
    required this.selectedIconName,
    required this.onIconSelected,
    this.title = 'Select Training Icon',
  });

  static Future<String?> show(
    BuildContext context, {
    required String selectedIconName,
    String title = 'Select Training Icon',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TrainingIconSelectorBottomSheet(
        selectedIconName: selectedIconName,
        onIconSelected: (iconName) {
          Navigator.of(context).pop(iconName);
        },
        title: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: GridTypography.size20 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
              ),
              child: TrainingIconSelectorWidget(
                selectedIconName: selectedIconName,
                onIconSelected: onIconSelected,
                title: '', // No title since we have header
              ),
            ),
          ),
        ],
      ),
    );
  }
}