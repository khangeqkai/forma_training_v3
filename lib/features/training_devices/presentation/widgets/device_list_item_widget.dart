import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../domain/entities/training_device_entity.dart';
import '../controllers/training_device_controller.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../training_devices_strings.dart';
import '../../../../core/constants/app_strings.dart';

class DeviceListItemWidget extends ConsumerWidget {
  final TrainingDeviceEntity device;
  final int orderNumber;

  // Row height and the width reserved for "150mm" (on the 8-point grid).
  static const double _itemHeight = 56;
  static const double _sizeColumnWidth = 88;
  static const double _dialogMaxWidth = 416;

  const DeviceListItemWidget({
    super.key,
    required this.device,
    required this.orderNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    // The standard device can't be deleted, so it has no delete button
    final deletable = device.id != '00000000-0000-0000-0000-000000000001';

    return GlassCard(
      height: _itemHeight,
      borderRadius:
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.lg),
      borderColor: device.color.withValues(alpha: AppOpacity.x70),
      child: DecoratedBox(
        decoration: BoxDecoration(color: device.color),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Device info with order number
              Expanded(
                child: _MarqueeText(
                  key: ValueKey(
                      '${device.id}_${device.nickname}'), // Force rebuild when name changes
                  orderNumber: orderNumber,
                  deviceName: device.nickname,
                  textStyle:
                      Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: colorScheme.onSurface,
                              ) ??
                          const TextStyle(),
                ),
              ),

              // Size info - fixed width for consistent left alignment
              Container(
                width: _sizeColumnWidth,
                alignment: Alignment.centerLeft,
                child: Text(
                  TrainingDevicesStrings.sizeMm(device.sizeMm.toInt()),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ),
              if (deletable)
                IconButton(
                  onPressed: () => _showDeleteConfirmation(context, ref),
                  tooltip: TrainingDevicesStrings.deleteDeviceNamed(
                      device.nickname),
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.onSurface,
                    size: AppIconSizes.md,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        
        return GlassDialog(
          maxWidth: _dialogMaxWidth,
          minHeight: AppComponentHeights.dialogMinimum,
          maxHeight: MediaQuery.of(dialogContext).size.height * 0.8,
          child: Padding(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.errorContainer.withValues(alpha: AppOpacity.x30),
                        colorScheme.error.withValues(alpha: AppOpacity.x20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  ),
                  child: Icon(
                    Icons.warning_rounded,
                    color: colorScheme.error,
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                  ),
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Device Name Title
                Text(
                  device.nickname,
                  style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Device Info and Warning
                Column(
                  children: [
                    // Device color and size info
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                      decoration: BoxDecoration(
                        color: device.color.withValues(alpha: AppOpacity.x20),
                        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                        border: Border.all(
                          color: device.color.withValues(alpha: AppOpacity.x40),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: AppIconSizes.md,
                            height: AppIconSizes.md,
                            decoration: BoxDecoration(
                              color: device.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
                                width: AppBorderWidth.thick,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.shadow.withValues(alpha: AppOpacity.x20),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                          Text(
                            TrainingDevicesStrings.sizeMm(device.sizeMm.toInt()),
                            style: Theme.of(dialogContext).textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Warning message
                    Text(
                      TrainingDevicesStrings.deleteDeviceWarning,
                      style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Action Buttons
                Row(
                  children: [
                    // Cancel Button - Material 3 Outlined Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text(AppStrings.cancel),
                      ),
                    ),
                    
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Delete Button - Material 3 Filled Button with error color
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _confirmDelete(dialogContext, context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          foregroundColor: colorScheme.onError,
                        ),
                        child: const Text(AppStrings.delete),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext dialogContext, BuildContext context, WidgetRef ref) async {
    Navigator.of(dialogContext).pop();
    
    final success = await ref
        .read(trainingDeviceControllerProvider.notifier)
        .deleteDevice(device.id);
        
    if (context.mounted) {
      if (success) {
        SnackBarService.showSuccess(
          context,
          TrainingDevicesStrings.deviceDeleted,
        );
      } else {
        final error = ref.read(trainingDeviceControllerProvider).error;
        SnackBarService.showError(
          context,
          error ?? TrainingDevicesStrings.deleteFailed,
        );
      }
    }
  }
}

class _MarqueeText extends StatefulWidget {
  final int orderNumber;
  final String deviceName;
  final TextStyle textStyle;

  const _MarqueeText({
    super.key,
    required this.orderNumber,
    required this.deviceName,
    required this.textStyle,
  });

  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText>
    with SingleTickerProviderStateMixin {
  /// Spacing between the repeats of the scrolling name.
  static const double _repeatGap = 64;

  late AnimationController _controller;
  late Animation<double> _animation;
  late ScrollController _scrollController;
  bool _needsScrolling = false;
  double _textWidth = 0;
  double _availableWidth = 0;

  @override
  void initState() {
    super.initState();
    // Initial controller - duration will be updated in _startScrolling
    _controller = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    _scrollController = ScrollController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback(_checkIfScrollingNeeded);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _checkIfScrollingNeeded(_) {
    if (!mounted) return;
    
    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '${widget.orderNumber}. ',
            style: widget.textStyle.copyWith(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: widget.deviceName,
            style: widget.textStyle.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );
    textPainter.layout();

    final renderBox = context.findRenderObject() as RenderBox?;
    _availableWidth = renderBox?.size.width ?? 0;
    _textWidth = textPainter.width;
    
    // Add some padding to account for text overflow
    if (_textWidth > (_availableWidth - 20) && _availableWidth > 0) {
      setState(() {
        _needsScrolling = true;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _startScrolling();
      });
    }
  }

  void _startScrolling() {
    if (!mounted) return;
    
    // Calculate duration based on text width for consistent speed
    // Base speed: 40 pixels per second (slower for better readability)
    const double pixelsPerSecond = 40.0;
    final double scrollDistance = _textWidth + _repeatGap; // Just scroll the text width + spacing
    final double durationSeconds = (scrollDistance / pixelsPerSecond).clamp(3.0, 15.0); // Min 3s, Max 15s
    
    // Reset controller with new duration
    _controller.stop();
    _controller.reset();
    _controller.duration = Duration(milliseconds: (durationSeconds * 1000).round());

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    _animation.addListener(() {
      if (_scrollController.hasClients && mounted) {
        // Scroll exactly the width of one text + spacing to reach the start of the next copy
        final scrollOffset = scrollDistance * _animation.value;
        _scrollController.jumpTo(scrollOffset);
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _controller.reset();
            _controller.forward();
          }
        });
      }
    });

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (!_needsScrolling) {
      return RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${widget.orderNumber}. ',
              style: widget.textStyle.copyWith(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: widget.deviceName,
              style: widget.textStyle.copyWith(fontWeight: FontWeight.w400),
            ),
          ],
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      );
    }

    return ClipRect(
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${widget.orderNumber}. ',
                    style: widget.textStyle.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: widget.deviceName,
                    style: widget.textStyle.copyWith(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              maxLines: 1,
            ),
            const SizedBox(width: _MarqueeTextState._repeatGap),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${widget.orderNumber}. ',
                    style: widget.textStyle.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: widget.deviceName,
                    style: widget.textStyle.copyWith(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}