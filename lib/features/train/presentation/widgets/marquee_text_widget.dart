import 'package:flutter/material.dart';

class MarqueeTextWidget extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final CrossAxisAlignment scrollAxisAlignment;

  const MarqueeTextWidget({
    super.key,
    required this.text,
    this.style,
    this.scrollAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  State<MarqueeTextWidget> createState() => _MarqueeTextWidgetState();
}

class _MarqueeTextWidgetState extends State<MarqueeTextWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scrollAnimation;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animationController = AnimationController(
      duration: const Duration(seconds: 6), // Slow scrolling
      vsync: this,
    );
    
    // Start scrolling after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _startScrolling();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startScrolling() {
    _scrollAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.linear,
    ));

    _scrollAnimation.addListener(() {
      if (_scrollController.hasClients) {
        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final scrollPosition = _scrollAnimation.value * maxScrollExtent;
        _scrollController.jumpTo(scrollPosition);
      }
    });

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Pause at the end, then restart
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _animationController.reset();
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                _animationController.forward();
              }
            });
          }
        });
      }
    });

    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Text(
        '${widget.text}     ', // Add padding at the end
        style: widget.style,
        maxLines: 1,
      ),
    );
  }
}

/// Helper widget that automatically determines if text needs scrolling
class AutoScrollingText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const AutoScrollingText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        
        // If text fits, show normal text
        if (textPainter.width <= constraints.maxWidth) {
          return Text(
            text,
            style: style,
            maxLines: 1,
          );
        }
        
        // If text overflows, show scrolling text
        return MarqueeTextWidget(
          text: text,
          style: style,
          scrollAxisAlignment: CrossAxisAlignment.start,
        );
      },
    );
  }
}