import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../navigation/domain/entities/navigation_state.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../../../core/widgets/header_icon_button.dart';

/// Round Profile button in the Home header.
class ProfileAvatarButton extends ConsumerWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HeaderIconButton(
      icon: Icons.person,
      label: AppTab.profile.label,
      onPressed: () => ref
          .read(navigationControllerProvider.notifier)
          .changeTab(AppTab.profile),
    );
  }
}
