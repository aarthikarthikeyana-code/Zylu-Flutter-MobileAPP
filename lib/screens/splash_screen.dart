import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../widgets/zylu_logo.dart';

/// Screen 1: Clean white branded Zylu Splash Screen with 3D illustration & wave accents.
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
  late final Animation<double> _fadeIn;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _fadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 1.0, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onFinished();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZyluColors.background,
      body: GestureDetector(
        onTap: widget.onFinished,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            // Bottom curved red & black brand wave
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 220,
              child: CustomPaint(
                painter: _SplashWavePainter(),
              ),
            ),

            // Foreground content
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: FadeTransition(
                          opacity: _fadeIn,
                          child: Column(
                            children: [
                              const SizedBox(height: 44),
                              const ZyluLogo(scale: 1.05),
                              const SizedBox(height: 26),
                              const Text(
                                'Employee\nManagement',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ZyluColors.textPrimary,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  height: 1.12,
                                  letterSpacing: -0.7,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Smart People. Stronger Team.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ZyluColors.textSecondary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              // 3D character illustration blended cleanly over the white/wave base
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight: 330,
                                  ),
                                  child: Image.asset(
                                    'assets/images/splash_character.jpg',
                                    fit: BoxFit.contain,
                                    colorBlendMode: BlendMode.multiply,
                                    color: Colors.white,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.badge_rounded,
                                      size: 140,
                                      color: ZyluColors.primaryRed,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              // Bottom loading bar
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 88,
                                ),
                                child: AnimatedBuilder(
                                  animation: _progress,
                                  builder: (context, _) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        height: 6,
                                        color: Colors.white
                                            .withValues(alpha: 0.22),
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor:
                                              _progress.value.clamp(0.12, 1.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: ZyluColors.primaryRed,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 26),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final redPaint = Paint()
      ..color = ZyluColors.primaryRed
      ..style = PaintingStyle.fill;

    final redPath = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.04,
        size.width * 0.72,
        size.height * 0.36,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.50,
        size.width,
        size.height * 0.32,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(redPath, redPaint);

    final blackPaint = Paint()
      ..color = ZyluColors.textPrimary
      ..style = PaintingStyle.fill;

    final blackPath = Path()
      ..moveTo(0, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.42,
        size.width * 0.88,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.96,
        size.height * 0.77,
        size.width,
        size.height * 0.74,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(blackPath, blackPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
