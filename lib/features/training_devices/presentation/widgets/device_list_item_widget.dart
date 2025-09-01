import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_device_entity.dart';
import '../controllers/training_device_controller.dart';

class DeviceListItemWidget extends ConsumerWidget {
  final TrainingDeviceEntity device;
  final int orderNumber;

  const DeviceListItemWidget({
    super.key,
    required this.device,
    required this.orderNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          height: 56, // Fixed height divisible by 8
          decoration: BoxDecoration(
            color: device.color,
            borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
            border: Border.all(
              color: device.color.withValues(alpha: 0.7),
              width: 0.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: !device.isDefault ? () => _showDeleteConfirmation(context, ref) : null,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  vertical: 8, // 8px padding top/bottom for 56px total height
                ),
                child: Row(
                  children: [
                    // Device info with order number
                    Expanded(
                      child: _MarqueeText(
                        key: ValueKey('${device.id}_${device.nickname}'), // Force rebuild when name changes
                        orderNumber: orderNumber,
                        deviceName: device.nickname,
                        textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontSize: 20,
                        ) ?? const TextStyle(),
                      ),
                    ),
                    
                    // Size info - fixed width for consistent left alignment
                    Container(
                      width: 88, // Fixed width to accommodate "150mm" at font size 20
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${device.sizeMm.toInt()}mm',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
        
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    minHeight: 200,
                    maxHeight: MediaQuery.of(dialogContext).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primaryContainer.withValues(alpha: 0.9),
                        colorScheme.secondary.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.5),
                          colorScheme.secondaryContainer.withValues(alpha: 0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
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
                                colorScheme.errorContainer.withValues(alpha: 0.3),
                                colorScheme.error.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.warning_rounded,
                            color: colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Device Name Title
                        Text(
                          device.nickname,
                          style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(dialogContext).textTheme.headlineSmall?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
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
                                color: device.color.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: device.color.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: device.color,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                  Text(
                                    '${device.sizeMm.toInt()}mm',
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
                              'Are you sure you want to delete this device?\n\nThis action cannot be undone.',
                              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: (Theme.of(dialogContext).textTheme.bodyMedium?.fontSize ?? 14) *
                                    ResponsiveUtils.responsiveFontScale(context),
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
                                child: const Text('Cancel'),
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
                                child: const Text('Delete'),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Future<void> _confirmDelete(BuildContext dialogContext, BuildContext context, WidgetRef ref) async {
    Navigator.of(dialogContext).pop();
    
    final success = await ref
        .read(trainingDeviceControllerProvider.notifier)
        .deleteDevice(device.id);
        
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Device deleted successfully',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        final error = ref.read(trainingDeviceControllerProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error ?? 'Failed to delete device',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            duration: const Duration(seconds: 4),
          ),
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
    final double scrollDistance = _textWidth + 60; // Just scroll the text width + spacing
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
            const SizedBox(width: 60), // Spacing between repeats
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