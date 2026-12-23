import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../widgets/zylu_logo.dart';

/// Screen 1: Full-screen responsive 5-phase cinematic Zylu Splash Screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cameraZoom;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoEntrance;
  late final Animation<double> _logoSweep;
  late final Animation<double> _titleReveal;
  late final Animation<double> _taglineReveal;
  late final Animation<double> _panelReveal;
  late final Animation<double> _characterReveal;
  late final Animation<double> _waveReveal;
  late final Animation<double> _progress;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );

    // Phase 1: Subtle camera-like zoom-in across the whole composition
    _cameraZoom = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
    );

    // Phase 2: 3D Zylu logo reveal + light sweep
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.06, 0.34, curve: Curves.easeOut),
    );
    _logoEntrance = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.06, 0.42, curve: Curves.easeOutBack),
    );
    _logoSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.64, curve: Curves.easeInOut),
    );

    // Phase 3: Heading & tagline dimensional reveal
    _titleReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.54, curve: Curves.easeOutCubic),
    );
    _taglineReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.64, curve: Curves.easeOutCubic),
    );

    // Phase 4: White character panel & female character upward reveal
    _panelReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.64, curve: Curves.easeOutCubic),
    );
    _characterReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.72, curve: Curves.easeOutCubic),
    );

    // Phase 5: Bottom red & navy curves + progress bar + brief final hold (0.86 -> 1.0)
    _waveReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.78, curve: Curves.easeOutCubic),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.86, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completeSplash();
      }
    });
    _controller.forward();
  }

  void _completeSplash() {
    if (_navigated || !mounted) return;
    _navigated = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: ZyluColors.background,
      body: GestureDetector(
        onTap: _completeSplash,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = reduceMotion ? 1.0 : _controller.value;
            final zoomScale = reduceMotion
                ? 1.0
                : 1.04 - (0.04 * _cameraZoom.value);

            return Transform.scale(
              scale: zoomScale,
              child: Stack(
                children: [
                  // Phase 1: Soft pink gradient + volumetric rays + glowing particles
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CinematicBackdropPainter(progress: t),
                    ),
                  ),

                  // Responsive full-screen composition (no clipping or overflow)
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final h = constraints.maxHeight;
                        final w = constraints.maxWidth;
                        final logoScale = (h / 760).clamp(0.76, 1.08);
                        final titleSize = (h * 0.042).clamp(22.0, 32.0);
                        final taglineSize = (h * 0.019).clamp(12.5, 15.5);
                        final waveHeight = (h * 0.14).clamp(76.0, 128.0);
                        final topGap = (h * 0.036).clamp(14.0, 34.0);

                        return Column(
                          children: [
                            SizedBox(height: topGap),

                            // Phase 2: 3D Zylu Logo + glowing halo + light sweep
                            _buildLogo(reduceMotion, logoScale),

                            SizedBox(height: (h * 0.024).clamp(10.0, 22.0)),

                            // Phase 3: Heading & Tagline
                            _buildHeading(reduceMotion, titleSize),
                            SizedBox(height: (h * 0.010).clamp(5.0, 10.0)),
                            _buildTagline(reduceMotion, taglineSize),

                            SizedBox(height: (h * 0.022).clamp(10.0, 20.0)),

                            // Phase 4: White character panel + female character
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  (w * 0.09).clamp(20.0, 42.0),
                                  0,
                                  (w * 0.09).clamp(20.0, 42.0),
                                  waveHeight * 0.52,
                                ),
                                child: _buildCharacterPanel(reduceMotion, t),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // Phase 5: Animated Red & Navy bottom curves + flowing light sweep
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: (MediaQuery.sizeOf(context).height * 0.155)
                            .clamp(84.0, 140.0) +
                        bottomInset,
                    child: IgnorePointer(
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          reduceMotion
                              ? 0.0
                              : 36 * (1 - _waveReveal.value),
                        ),
                        child: CustomPaint(
                          painter: _SplashWavePainter(phase: t),
                        ),
                      ),
                    ),
                  ),

                  // Glowing red progress pill inside SafeArea bottom
                  Positioned(
                    left: 78,
                    right: 78,
                    bottom: bottomInset + 18,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 6,
                        color: Colors.white.withValues(alpha: 0.24),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: reduceMotion
                              ? 1.0
                              : _progress.value.clamp(0.10, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: ZyluColors.primaryRed,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: ZyluColors.primaryRed
                                      .withValues(alpha: 0.65),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo(bool reduceMotion, double logoScale) {
    final e = reduceMotion ? 1.0 : _logoEntrance.value.clamp(0.0, 1.15);
    final f = reduceMotion ? 1.0 : _logoFade.value;
    final sweep = reduceMotion ? 1.0 : _logoSweep.value;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateY((1 - e) * 0.45)
      ..rotateX((1 - e) * 0.16);

    return Opacity(
      opacity: f,
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        child: Transform.scale(
          scale: 0.72 + (0.28 * e),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 180 * logoScale,
                height: 72 * logoScale,
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(999),
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.45 * f),
                      ZyluColors.primaryRed.withValues(alpha: 0.12 * f),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  final pos = -0.35 + (sweep * 1.7);
                  return LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: [
                      (pos - 0.20).clamp(0.0, 1.0),
                      pos.clamp(0.0, 1.0),
                      (pos + 0.20).clamp(0.0, 1.0),
                    ],
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.65),
                      Colors.transparent,
                    ],
                  ).createShader(bounds);
                },
                child: ZyluLogo(scale: 1.02 * logoScale),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeading(bool reduceMotion, double fontSize) {
    final v = reduceMotion ? 1.0 : _titleReveal.value;
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 20 * (1 - v)),
        child: Transform.scale(
          scale: 0.94 + (0.06 * v),
          child: Text(
            'Employee\nManagement',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ZyluColors.textPrimary,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.6,
              shadows: [
                Shadow(
                  color: ZyluColors.primaryRed.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTagline(bool reduceMotion, double fontSize) {
    final v = reduceMotion ? 1.0 : _taglineReveal.value;
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - v)),
        child: Text(
          'Smart People. Stronger Team.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ZyluColors.textSecondary,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCharacterPanel(bool reduceMotion, double t) {
    final panelV = reduceMotion ? 1.0 : _panelReveal.value;
    final charV = reduceMotion ? 1.0 : _characterReveal.value;
    final floatY =
        reduceMotion ? 0.0 : math.sin(t * math.pi * 2) * 3.0 * charV;
    final sweep = reduceMotion ? 1.0 : _logoSweep.value;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Opacity(
        opacity: panelV,
        child: Transform.scale(
          scale: 0.92 + (0.08 * panelV),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: ZyluColors.primaryRed.withValues(alpha: 0.08 * panelV),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04 * panelV),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Opacity(
              opacity: charV,
              child: Transform.translate(
                offset: Offset(0, (32 * (1 - charV)) + floatY),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: Image.asset(
                        'assets/images/splash_character.jpg',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.badge_rounded,
                          size: 120,
                          color: ZyluColors.primaryRed,
                        ),
                      ),
                    ),
                    // Subtle tablet light reflection sheen
                    Positioned(
                      left: 36,
                      bottom: 42,
                      width: 84,
                      height: 52,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: (math.sin(sweep * math.pi) * 0.30)
                              .clamp(0.0, 0.30),
                          child: Transform.rotate(
                            angle: -0.45,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                gradient: const LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.white70,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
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
}

class _CinematicBackdropPainter extends CustomPainter {
  _CinematicBackdropPainter({required this.progress});

  final double progress;

  static const List<Offset> _particleSeeds = <Offset>[
    Offset(0.12, 0.16),
    Offset(0.24, 0.30),
    Offset(0.38, 0.12),
    Offset(0.56, 0.24),
    Offset(0.72, 0.11),
    Offset(0.84, 0.28),
    Offset(0.18, 0.44),
    Offset(0.66, 0.38),
    Offset(0.88, 0.48),
    Offset(0.45, 0.36),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    final shift = math.sin(progress * math.pi * 2) * 0.06;

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-0.2 + shift, -1.0),
        end: Alignment(0.2 - shift, 0.72),
        colors: const [
          Color(0xFFFFBFC6),
          Color(0xFFFFDADF),
          Color(0xFFFFEEF0),
          ZyluColors.background,
        ],
        stops: const [0.0, 0.26, 0.50, 0.74],
      ).createShader(bgRect);

    canvas.drawRect(bgRect, bgPaint);

    // Volumetric diagonal light ray
    final rayPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(bgRect);

    final rayOffset = (progress - 0.5) * size.width * 0.24;
    final ray = Path()
      ..moveTo(size.width * 0.18 + rayOffset, 0)
      ..lineTo(size.width * 0.38 + rayOffset, 0)
      ..lineTo(size.width * 0.66 + rayOffset, size.height * 0.52)
      ..lineTo(size.width * 0.42 + rayOffset, size.height * 0.52)
      ..close();
    canvas.drawPath(ray, rayPaint);

    // Ambient glowing particles
    for (int i = 0; i < _particleSeeds.length; i++) {
      final seed = _particleSeeds[i];
      final yDrift = ((seed.dy - (progress * 0.12)) % 0.58);
      final cx = seed.dx * size.width;
      final cy = yDrift * size.height;
      final pulse =
          0.32 + (0.42 * (0.5 + 0.5 * math.sin((progress * math.pi * 2) + i)));
      final radius = 2.0 + (i % 3) * 1.1;

      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(cx, cy), radius, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SplashWavePainter extends CustomPainter {
  _SplashWavePainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final waveOffset = math.sin(phase * math.pi * 2) * 7.0;

    final redPaint = Paint()
      ..color = ZyluColors.primaryRed
      ..style = PaintingStyle.fill;

    final redPath = Path()
      ..moveTo(0, size.height * 0.36 + waveOffset * 0.5)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.04 - waveOffset,
        size.width * 0.72,
        size.height * 0.34 + waveOffset * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.48 + waveOffset * 0.4,
        size.width,
        size.height * 0.28 - waveOffset * 0.4,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(redPath, redPaint);

    // Moving light sweep along the red curve
    final sweepPos = (phase * 1.4).clamp(0.0, 1.0);
    final sweepPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: [
          (sweepPos - 0.18).clamp(0.0, 1.0),
          sweepPos,
          (sweepPos + 0.18).clamp(0.0, 1.0),
        ],
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.08),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final crest = Path()
      ..moveTo(0, size.height * 0.36 + waveOffset * 0.5)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.04 - waveOffset,
        size.width * 0.72,
        size.height * 0.34 + waveOffset * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.48 + waveOffset * 0.4,
        size.width,
        size.height * 0.28 - waveOffset * 0.4,
      );
    canvas.drawPath(crest, sweepPaint);

    final navyPaint = Paint()
      ..color = ZyluColors.textPrimary
      ..style = PaintingStyle.fill;

    final navyPath = Path()
      ..moveTo(0, size.height * 0.70 - waveOffset * 0.4)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.38 + waveOffset * 0.7,
        size.width * 0.88,
        size.height * 0.68 - waveOffset * 0.4,
      )
      ..quadraticBezierTo(
        size.width * 0.96,
        size.height * 0.73,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(navyPath, navyPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashWavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
