import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';

/// Soft pink/blush atmospheric backdrop tying all screens to the Zylu Splash Screen.
class ZyluBackdrop extends StatelessWidget {
  const ZyluBackdrop({
    super.key,
    required this.child,
    this.blushHeight = 250,
  });

  final Widget child;
  final double blushHeight;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: ZyluColors.background),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: blushHeight,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ZyluColors.blushTop.withValues(alpha: 0.72),
                    ZyluColors.blushMid.withValues(alpha: 0.55),
                    ZyluColors.background.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          width: 210,
          height: 210,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ZyluColors.primaryRed.withValues(alpha: 0.09),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// 3D-inspired rounded card with layered shadows, highlight border, and subtle press-tilt.
class Zylu3DCard extends StatefulWidget {
  const Zylu3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.boxShadow,
    this.enableTilt = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final bool enableTilt;

  @override
  State<Zylu3DCard> createState() => _Zylu3DCardState();
}

class _Zylu3DCardState extends State<Zylu3DCard> {
  bool _pressed = false;
  Offset _localTilt = Offset.zero;

  void _updateTilt(Offset localPosition, Size size) {
    if (!widget.enableTilt || size.width <= 0 || size.height <= 0) return;
    final dx = ((localPosition.dx / size.width) - 0.5).clamp(-0.5, 0.5);
    final dy = ((localPosition.dy / size.height) - 0.5).clamp(-0.5, 0.5);
    setState(() {
      _pressed = true;
      _localTilt = Offset(dy * -0.05, dx * 0.05);
    });
  }

  void _resetTilt() {
    if (!_pressed && _localTilt == Offset.zero) return;
    setState(() {
      _pressed = false;
      _localTilt = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final interactive = widget.onTap != null;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(reduce ? 0.0 : _localTilt.dx)
      ..rotateY(reduce ? 0.0 : _localTilt.dy);

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      transform: matrix,
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.gradient == null
            ? (widget.backgroundColor ?? ZyluColors.surfaceCard)
            : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.borderColor ?? ZyluColors.borderLight,
          width: 1.1,
        ),
        boxShadow: widget.boxShadow ??
            (_pressed ? ZyluShadows.card : ZyluShadows.elevated),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    if (!interactive && !widget.enableTilt) return card;

    return Listener(
      onPointerDown: (e) {
        if (reduce) return;
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          _updateTilt(box.globalToLocal(e.position), box.size);
        }
      },
      onPointerUp: (_) => _resetTilt(),
      onPointerCancel: (_) => _resetTilt(),
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? 0.982 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: card,
      ),
    );
  }
}

/// Subtle frosted glassmorphism surface for headers, search bars, and overlays.
class ZyluGlassSurface extends StatelessWidget {
  const ZyluGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 18,
    this.padding = const EdgeInsets.all(12),
    this.tintColor,
    this.borderColor,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? tintColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: (tintColor ?? Colors.white).withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.94),
              width: 1.2,
            ),
            boxShadow: ZyluShadows.card,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Animated numeric counter for Dashboard & Reports KPIs.
class ZyluAnimatedCounter extends StatelessWidget {
  const ZyluAnimatedCounter({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
    this.durationMs = 550,
  });

  final int value;
  final TextStyle style;
  final String suffix;
  final int durationMs;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text('$value$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return Text('${animated.round()}$suffix', style: style);
      },
    );
  }
}

/// Custom-painted 3D-inspired radial progress ring for workforce analytics.
class ZyluProgressRing extends StatelessWidget {
  const ZyluProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.trackColor = ZyluColors.surfaceLight,
    this.size = 86,
    this.strokeWidth = 9,
    this.centerText,
    this.centerStyle,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final String? centerText;
  final TextStyle? centerStyle;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    final reduce = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduce ? target : 0.0, end: target),
      duration: Duration(milliseconds: reduce ? 0 : 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  progress: value,
                  color: color,
                  trackColor: trackColor,
                  strokeWidth: strokeWidth,
                ),
              ),
              if (centerText != null)
                Text(
                  centerText!,
                  style: centerStyle ??
                      TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: size * 0.22,
                        fontWeight: FontWeight.w800,
                      ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.005) return;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 3
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = math.pi * 2 * progress;
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
