import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../training_session_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Tells the user how the device link of a running session stands, just
/// above the bottom bar where a thumb reaches it.
///
/// Shows, most urgent first: resuming ([isResuming]), reconnecting, lost
/// (with Reconnect and Find device), no data, and the hint that the screen
/// may lock. It stays until the problem is solved, so the user is never left
/// on a frozen screen without a way back. Place it directly in the page
/// [Stack].
class TrainingLinkBanner extends ConsumerWidget {
  const TrainingLinkBanner({
    super.key,
    this.lostDetail,
    this.isResuming = false,
  });

  /// What happens to the session while the device is gone, e.g. "Your rep
  /// will restart once it's back."
  final String? lostDetail;

  /// The page is restarting the device stream after a pause.
  final bool isResuming;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = ref.watch(trainingLinkControllerProvider);
    final content = _contentFor(context, ref, link);
    final geometry = BottomBarGeometry.of(context);

    return Positioned(
      left: AppSpacing.md,
      right: AppSpacing.md,
      bottom: BottomBarGeometry.bottomOffset(context) +
          geometry.height +
          AppSpacing.sm,
      child: Semantics(
        liveRegion: true,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: content == null
              ? const SizedBox.shrink()
              : _BannerCard(key: ValueKey(content.title), content: content),
        ),
      ),
    );
  }

  _BannerContent? _contentFor(
      BuildContext context, WidgetRef ref, TrainingLinkState link) {
    TrainingLinkController linkController() =>
        ref.read(trainingLinkControllerProvider.notifier);

    if (isResuming) {
      return const _BannerContent(
        title: TrainingSessionStrings.linkResumingTitle,
        message: TrainingSessionStrings.linkResumingMessage,
        busy: true,
      );
    }

    switch (link.status) {
      case TrainingLinkStatus.reconnecting:
        return const _BannerContent(
          title: TrainingSessionStrings.linkReconnectingTitle,
          message: TrainingSessionStrings.linkReconnectingMessage,
          busy: true,
        );
      case TrainingLinkStatus.lost:
        final detail = lostDetail;
        return _BannerContent(
          title: TrainingSessionStrings.linkLostTitle,
          message: detail == null
              ? TrainingSessionStrings.linkLostMessage
              : '$detail ${TrainingSessionStrings.linkLostMessage}',
          tone: NotificationTone.warning,
          icon: Icons.bluetooth_disabled,
          actions: [
            OutlinedButton(
              onPressed: () => showGlassDialog(
                context: context,
                builder: (_) => const DevicePairingDialog(),
              ),
              child: const Text(TrainingSessionStrings.findDevice),
            ),
            FilledButton(
              onPressed: () => linkController().reconnect(),
              child: const Text(TrainingSessionStrings.reconnect),
            ),
          ],
        );
      case TrainingLinkStatus.noData:
        return const _BannerContent(
          title: TrainingSessionStrings.linkNoDataTitle,
          message: TrainingSessionStrings.linkNoDataMessage,
          icon: Icons.sensors_off,
        );
      case TrainingLinkStatus.idle:
      case TrainingLinkStatus.live:
        break;
    }

    if (link.screenMayLock) {
      return _BannerContent(
        title: TrainingSessionStrings.screenMayLockTitle,
        message: TrainingSessionStrings.screenMayLockMessage,
        icon: Icons.screen_lock_portrait,
        actions: [
          TextButton(
            onPressed: () => linkController().dismissScreenHint(),
            child: const Text(TrainingSessionStrings.gotIt),
          ),
        ],
      );
    }
    return null;
  }
}

class _BannerContent {
  const _BannerContent({
    required this.title,
    required this.message,
    this.tone = NotificationTone.info,
    this.icon,
    this.busy = false,
    this.actions = const [],
  });

  final String title;
  final String message;
  final NotificationTone tone;
  final IconData? icon;

  /// Something is in progress: a spinner instead of an icon.
  final bool busy;
  final List<Widget> actions;
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({super.key, required this.content});

  final _BannerContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = content.tone.color(theme.colorScheme);
    final iconSize =
        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);

    final leading = content.busy
        ? SizedBox.square(
            dimension: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: AppBorderWidth.thick,
              color: color,
            ),
          )
        : Icon(content.icon ?? content.tone.icon, color: color, size: iconSize);

    return GlassCard(
      style: GlassCardStyle.tinted,
      padding: AppEdgeInsets.md,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(content.message, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (content.actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final (index, action) in content.actions.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.sm),
                  action,
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
