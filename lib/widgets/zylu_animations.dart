import 'package:flutter/material.dart';

/// Smooth staggered fade + subtle upward slide entrance respecting reduced-motion.
class ZyluEntrance extends StatelessWidget {
  const ZyluEntrance({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.durationMs = 360,
    this.offsetY = 14,
  });

  final Widget child;
  final int delayMs;
  final int durationMs;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    final totalMs = delayMs + durationMs;
    final startFraction = totalMs == 0 ? 0.0 : (delayMs / totalMs).clamp(0.0, 0.8);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFraction, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - value)),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

/// Subtle tactile scale-down on press without distracting bounce.
class ZyluScaleTap extends StatefulWidget {
  const ZyluScaleTap({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ZyluScaleTap> createState() => _ZyluScaleTapState();
}

class _ZyluScaleTapState extends State<ZyluScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) {
        if (!reduce && mounted) setState(() => _pressed = true);
      },
      onPointerUp: (_) {
        if (_pressed && mounted) setState(() => _pressed = false);
      },
      onPointerCancel: (_) {
        if (_pressed && mounted) setState(() => _pressed = false);
      },
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Smooth slide + fade route transition for secondary screens.
class ZyluRoute {
  ZyluRoute._();

  static Route<T> slideFade<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
