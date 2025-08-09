import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';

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
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.2),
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
                  color: theme.colorScheme.surface.withValues(alpha: 0.8),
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
                padding: const EdgeInsets.all(4),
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
                  size: ResponsiveUtils.responsiveIconSize(context, 16),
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

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Profile Picture',
            style: theme.textTheme.titleLarge,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          _buildOption(
            context,
            ref,
            icon: Icons.photo_camera,
            title: 'Take Photo',
            onTap: () => _pickImage(context, ImageSource.camera),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          _buildOption(
            context,
            ref,
            icon: Icons.photo_library,
            title: 'Choose from Gallery',
            onTap: () => _pickImage(context, ImageSource.gallery),
          ),
          if (hasCurrentImage) ...[
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            _buildOption(
              context,
              ref,
              icon: Icons.delete_outline,
              title: 'Remove Photo',
              isDestructive: true,
              onTap: () => _deleteImage(context),
            ),
          ],
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    final color = isDestructive ? theme.colorScheme.error : theme.colorScheme.primary;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(color: color),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Future<void> _pickImage(BuildContext modalContext, ImageSource source) async {
    Navigator.pop(modalContext);

    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (image != null) {
      
      // Use parent context and ref which should still be available
      if (parentContext.mounted) {
        try {
          // Show immediate loading feedback on parent context
          ScaffoldMessenger.of(parentContext).showSnackBar(
            const SnackBar(
              content: Text('Uploading profile picture...'),
              duration: Duration(seconds: 3),
            ),
          );

          await parentRef.read(profileControllerProvider.notifier).uploadProfilePicture(
                userId: userId,
                imageFile: image,
              );

          // No need to refresh profile - uploadProfilePicture already updates the state

          if (parentContext.mounted) {
            final profileState = parentRef.read(profileControllerProvider);
            
            if (profileState.error != null) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                SnackBar(
                  content: Text(profileState.error!),
                  backgroundColor: Theme.of(parentContext).colorScheme.error,
                ),
              );
            } else {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                SnackBar(
                  content: const Text('Profile picture updated successfully!'),
                  backgroundColor: Theme.of(parentContext).colorScheme.primary,
                ),
              );
            }
          }
        } catch (e) {
          if (parentContext.mounted) {
            ScaffoldMessenger.of(parentContext).showSnackBar(
              SnackBar(
                content: const Text('Upload failed. Please try again.'),
                backgroundColor: Theme.of(parentContext).colorScheme.error,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _deleteImage(BuildContext modalContext) async {
    Navigator.pop(modalContext);

    if (parentContext.mounted) {
      try {
        ScaffoldMessenger.of(parentContext).showSnackBar(
          const SnackBar(
            content: Text('Removing profile picture...'),
            duration: Duration(seconds: 2),
          ),
        );

        await parentRef.read(profileControllerProvider.notifier).deleteProfilePicture(
              userId: userId,
            );

        if (parentContext.mounted) {
          final profileState = parentRef.read(profileControllerProvider);
          if (profileState.error != null) {
            ScaffoldMessenger.of(parentContext).showSnackBar(
              SnackBar(
                content: Text(profileState.error!),
                backgroundColor: Theme.of(parentContext).colorScheme.error,
              ),
            );
          } else {
            ScaffoldMessenger.of(parentContext).showSnackBar(
              const SnackBar(
                content: Text('Profile picture removed successfully!'),
              ),
            );
          }
        }
      } catch (e) {
        if (parentContext.mounted) {
          ScaffoldMessenger.of(parentContext).showSnackBar(
            SnackBar(
              content: Text('Delete failed: $e'),
              backgroundColor: Theme.of(parentContext).colorScheme.error,
            ),
          );
        }
      }
    }
  }
}