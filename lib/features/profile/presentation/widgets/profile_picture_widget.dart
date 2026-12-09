import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';

class ProfilePictureWidget extends ConsumerWidget {
  final String? profilePictureUrl;
  final double size;
  final VoidCallback? onTap;
  final bool showEditIcon;

  const ProfilePictureWidget({
    super.key,
    this.profilePictureUrl,
    this.size = 64.0,
    this.onTap,
    this.showEditIcon = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final theme = Theme.of(context);
    final responsiveSize = ResponsiveUtils.responsiveSpacing(context, size);

    return GestureDetector(
      onTap: onTap ?? () => _showImagePickerModal(context, ref),
      child: Stack(
        children: [
          Container(
            width: responsiveSize,
            height: responsiveSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.primary.withValues(alpha: AppOpacity.x10),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: AppOpacity.x20),
                width: 2,
              ),
            ),
            child: profilePictureUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(responsiveSize / 2),
                    child: CachedNetworkImage(
                      imageUrl: profilePictureUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildPlaceholder(theme, responsiveSize),
                      errorWidget: (context, url, error) => _buildPlaceholder(theme, responsiveSize),
                    ),
                  )
                : _buildPlaceholder(theme, responsiveSize),
          ),
          // Upload progress indicator
          if (profileState.isUploadingProfilePicture)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surface.withValues(alpha: AppOpacity.x80),
                ),
                child: Center(
                  child: SizedBox(
                    width: responsiveSize * 0.4,
                    height: responsiveSize * 0.4,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Edit icon
          if (showEditIcon && !profileState.isUploadingProfilePicture)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(ThemeData theme, double size) {
    return Icon(
      Icons.person,
      size: size * 0.6,
      color: theme.colorScheme.primary,
    );
  }

  void _showImagePickerModal(BuildContext context, WidgetRef ref) {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    showDialog<void>(
      context: context,
      builder: (modalContext) => _ProfilePictureModal(
        userId: currentUser.id,
        hasCurrentImage: profilePictureUrl != null,
        parentContext: context,  // Pass the parent context
        parentRef: ref,          // Pass the parent ref
      ),
    );
  }
}

class _ProfilePictureModal extends ConsumerWidget {
  /// Longest side, in pixels, of a picked photo.
  static const double _maxPickedImageSize = 800;
  final String userId;
  final bool hasCurrentImage;
  final BuildContext parentContext;
  final WidgetRef parentRef;

  const _ProfilePictureModal({
    required this.userId,
    required this.hasCurrentImage,
    required this.parentContext,
    required this.parentRef,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Profile Picture Icon
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    AppColors.accent.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.person,
                color: colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Title
            Text(
              ProfileStrings.profilePicture,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Content
            Text(
              ProfileStrings.chooseHowYouDLike,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Action Buttons
            Column(
              children: [
                // Take Photo Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _pickImage(context, ImageSource.camera),
                    icon: Icon(
                      Icons.photo_camera,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                    label: const Text(ProfileStrings.takePhoto),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Choose from Gallery Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _pickImage(context, ImageSource.gallery),
                    icon: Icon(
                      Icons.photo_library,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                    label: const Text(ProfileStrings.chooseFromGallery),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                    ),
                  ),
                ),
                
                // Remove Photo Button (if has current image)
                if (hasCurrentImage) ...[
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _deleteImage(context),
                      icon: Icon(
                        Icons.delete_outline,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                      ),
                      label: const Text(ProfileStrings.removePhoto),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.error,
                        foregroundColor: colorScheme.onError,
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                        ),
                      ),
                    ),
                  ),
                ],
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Cancel Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                    ),
                    child: const Text(AppStrings.cancel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext modalContext, ImageSource source) async {
    Navigator.pop(modalContext);

    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: _maxPickedImageSize,
      maxHeight: _maxPickedImageSize,
      imageQuality: 85,
    );

    if (image != null) {
      
      // Use parent context and ref which should still be available
      if (parentContext.mounted) {
        try {
          // Show immediate loading feedback on parent context
          SnackBarService.showLoading(
            parentContext, 
            'Uploading profile picture...',
            duration: const Duration(seconds: 3),
          );

          await parentRef.read(profileControllerProvider.notifier).uploadProfilePicture(
                userId: userId,
                imageFile: image,
              );

          // No need to refresh profile - uploadProfilePicture already updates the state

          if (parentContext.mounted) {
            final profileState = parentRef.read(profileControllerProvider);
            
            if (profileState.error != null) {
              SnackBarService.showError(parentContext, profileState.error!);
            } else {
              SnackBarService.showSuccess(parentContext, 'Profile picture updated successfully!');
            }
          }
        } catch (e) {
          if (parentContext.mounted) {
            SnackBarService.showError(parentContext, 'Upload failed. Please try again.');
          }
        }
      }
    }
  }

  Future<void> _deleteImage(BuildContext modalContext) async {
    Navigator.pop(modalContext);

    if (parentContext.mounted) {
      try {
        SnackBarService.showLoading(
          parentContext, 
          'Removing profile picture...',
          duration: const Duration(seconds: 2),
        );

        await parentRef.read(profileControllerProvider.notifier).deleteProfilePicture(
              userId: userId,
            );

        if (parentContext.mounted) {
          final profileState = parentRef.read(profileControllerProvider);
          if (profileState.error != null) {
            SnackBarService.showError(parentContext, profileState.error!);
          } else {
            SnackBarService.showSuccess(parentContext, 'Profile picture removed successfully!');
          }
        }
      } catch (e) {
        if (parentContext.mounted) {
          SnackBarService.showError(parentContext, 'Delete failed: $e');
        }
      }
    }
  }
}