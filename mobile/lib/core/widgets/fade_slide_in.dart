import 'package:flutter/material.dart';

/// One-shot entrance animation: fade in + slight rise (+ optional scale).
///
/// Presentation-only helper used to stagger sections on premium screens.
/// Honors the OS reduced-motion setting (`MediaQuery.disableAnimations`)
/// by showing the child immediately. The internal controller is disposed
/// with the widget, and the delayed start is skipped when the widget is
/// removed before [delay] elapses.
class FadeSlideIn extends StatefulWidget {
  final Widget child;

  /// How long to wait before starting the animation.
  final Duration delay;

  /// Animation duration.
  final Duration duration;

  /// How far (px) the child starts below its final position.
  final double offset;

  /// Start scale — 1.0 disables the scale component.
  final double beginScale;

  /// Set false to render the child without animating.
  final bool enabled;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 450),
    this.offset = 16,
    this.beginScale = 1.0,
    this.enabled = true,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: widget.beginScale, end: 1.0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion — jump to the final frame.
      _controller.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      // child is built once and reused — only this small subtree
      // (Opacity/Transform) animates per frame.
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: _slide.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
        );
      },
    );
  }
}
