import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../widgets/zylu_logo.dart';

/// Screen 1: High-craft 3D-inspired motion graphics Zylu Splash Screen (5.8s).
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
  late final Animation<double> _energyRing;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoEntrance;
  late final Animation<double> _logoSweep;
  late final Animation<double> _titleLine1;
  late final Animation<double> _titleLine2;
  late final Animation<double> _taglineReveal;
  late final Animation<double> _accentLine;
  late final Animation<double> _panelReveal;
  late final Animation<double> _characterReveal;
  late final Animation<double> _floatingCards;
  late final Animation<double> _waveReveal;
  late final Animation<double> _progress;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5800),
    );

    // 1. Cinematic Opening: smooth camera dolly zoom-in + glowing energy ring
    _cameraZoom = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
    );
    _energyRing = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.48, curve: Curves.easeOutCubic),
    );

    // 2. Zylu Brand Reveal: 3D-inspired entrance + light sweep
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.30, curve: Curves.easeOut),
    );
    _logoEntrance = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.38, curve: Curves.easeOutBack),
    );
    _logoSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.62, curve: Curves.easeInOut),
    );

    // 3. Kinetic Typography: staggered lines + expanding red accent + tagline
    _titleLine1 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.44, curve: Curves.easeOutCubic),
    );
    _titleLine2 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.27, 0.50, curve: Curves.easeOutCubic),
    );
    _accentLine = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.56, curve: Curves.easeOutCubic),
    );
    _taglineReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.60, curve: Curves.easeOutCubic),
    );

    // 4. Employee Character Showcase + floating glassmorphism cards
    _panelReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.62, curve: Curves.easeOutCubic),
    );
    _characterReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.40, 0.70, curve: Curves.easeOutCubic),
    );
    _floatingCards = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.78, curve: Curves.easeOutBack),
    );

    // 5 & 6. Premium bottom waves + progress + final brand hold (0.86 -> 1.0)
    _waveReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.44, 0.76, curve: Curves.easeOutCubic),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 0.86, curve: Curves.easeInOutCubic),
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
                : 1.05 - (0.05 * _cameraZoom.value);

            return Transform.scale(
              scale: zoomScale,
              child: Stack(
                children: [
                  // 1. Soft pink/blush 3D backdrop: circular energy, streaks, parallax particles
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CinematicBackdropPainter(
                        progress: t,
                        energyProgress: reduceMotion ? 1.0 : _energyRing.value,
                      ),
                    ),
                  ),

                  // Responsive full-screen composition
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final h = constraints.maxHeight;
                        final w = constraints.maxWidth;
                        final logoScale = (h / 760).clamp(0.76, 1.08);
                        final titleSize = (h * 0.041).clamp(22.0, 32.0);
                        final taglineSize = (h * 0.0185).clamp(12.5, 15.5);
                        final waveHeight = (h * 0.14).clamp(76.0, 128.0);
                        final topGap = (h * 0.032).clamp(12.0, 30.0);

                        return Column(
                          children: [
                            SizedBox(height: topGap),

                            // 2. Zylu Brand Reveal: 3D entrance + glowing energy ring + light sweep
                            _buildLogo(reduceMotion, logoScale, t),

                            SizedBox(height: (h * 0.022).clamp(10.0, 20.0)),

                            // 3. Kinetic Typography + Accent Line + Tagline
                            _buildKineticHeading(reduceMotion, titleSize),
                            SizedBox(height: (h * 0.009).clamp(5.0, 9.0)),
                            _buildAccentBar(reduceMotion),
                            SizedBox(height: (h * 0.009).clamp(5.0, 9.0)),
                            _buildTagline(reduceMotion, taglineSize),

                            SizedBox(height: (h * 0.018).clamp(8.0, 18.0)),

                            // 4. Employee Character Showcase + Floating Glass Cards & Icons
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  (w * 0.05).clamp(12.0, 24.0),
                                  0,
                                  (w * 0.05).clamp(12.0, 24.0),
                                  waveHeight * 0.48,
                                ),
                                child: _buildCharacterShowcase(
                                  reduceMotion,
                                  t,
                                  w,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // 5. Animated Red & Navy bottom waves + glowing light trails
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
                              : 40 * (1 - _waveReveal.value),
                        ),
                        child: CustomPaint(
                          painter: _SplashWavePainter(phase: t),
                        ),
                      ),
                    ),
                  ),

                  // 6. Glowing red progress pill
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
                              : _progress.value.clamp(0.08, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: ZyluColors.primaryRed,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: ZyluColors.primaryRed
                                      .withValues(alpha: 0.72),
                                  blurRadius: 12,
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

  Widget _buildLogo(bool reduceMotion, double logoScale, double t) {
    final e = reduceMotion ? 1.0 : _logoEntrance.value.clamp(0.0, 1.15);
    final f = reduceMotion ? 1.0 : _logoFade.value;
    final sweep = reduceMotion ? 1.0 : _logoSweep.value;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateY((1 - e) * 0.65)
      ..rotateX((1 - e) * 0.22);

    return Opacity(
      opacity: f,
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        child: Transform.scale(
          scale: 0.68 + (0.32 * e),
          child: SizedBox(
            width: 210 * logoScale,
            height: 84 * logoScale,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Circular glowing ring around the logo
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LogoEnergyRingPainter(
                      progress: t,
                      opacity: f,
                    ),
                  ),
                ),
                // Soft radial bloom
                Container(
                  width: 176 * logoScale,
                  height: 68 * logoScale,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.55 * f),
                        ZyluColors.primaryRed.withValues(alpha: 0.14 * f),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                // Official Zylu Logo + cinematic light sweep
                ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    final pos = -0.35 + (sweep * 1.7);
                    return LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: [
                        (pos - 0.18).clamp(0.0, 1.0),
                        pos.clamp(0.0, 1.0),
                        (pos + 0.18).clamp(0.0, 1.0),
                      ],
                      colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.78),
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
      ),
    );
  }

  Widget _buildKineticHeading(bool reduceMotion, double fontSize) {
    final v1 = reduceMotion ? 1.0 : _titleLine1.value;
    final v2 = reduceMotion ? 1.0 : _titleLine2.value;

    final style = TextStyle(
      color: ZyluColors.textPrimary,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.10,
      letterSpacing: -0.6,
      shadows: [
        Shadow(
          color: ZyluColors.primaryRed.withValues(alpha: 0.12),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _kineticLine('Employee', v1, style, direction: -1),
        _kineticLine('Management', v2, style, direction: 1),
      ],
    );
  }

  Widget _kineticLine(
    String text,
    double v,
    TextStyle style, {
    required int direction,
  }) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX((1 - v) * 0.35);

    return Opacity(
      opacity: v,
      child: Transform(
        alignment: Alignment.center,
        transform: m,
        child: Transform.translate(
          offset: Offset(direction * 14 * (1 - v), 18 * (1 - v)),
          child: Text(text, textAlign: TextAlign.center, style: style),
        ),
      ),
    );
  }

  Widget _buildAccentBar(bool reduceMotion) {
    final v = reduceMotion ? 1.0 : _accentLine.value;
    return Opacity(
      opacity: v,
      child: Container(
        width: 44 * v,
        height: 3.5,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [
              ZyluColors.primaryRed,
              Color(0xFFFF6B75),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: ZyluColors.primaryRed.withValues(alpha: 0.35),
              blurRadius: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagline(bool reduceMotion, double fontSize) {
    final v = reduceMotion ? 1.0 : _taglineReveal.value;
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - v)),
        child: Text(
          'Smart People. Stronger Team.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ZyluColors.textSecondary,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.4 - (1.2 * v),
          ),
        ),
      ),
    );
  }

  Widget _buildCharacterShowcase(
    bool reduceMotion,
    double t,
    double screenWidth,
  ) {
    final panelV = reduceMotion ? 1.0 : _panelReveal.value;
    final charV = reduceMotion ? 1.0 : _characterReveal.value;
    final floatV = reduceMotion ? 1.0 : _floatingCards.value.clamp(0.0, 1.15);
    final floatY =
        reduceMotion ? 0.0 : math.sin(t * math.pi * 2) * 3.5 * charV;
    final sweep = reduceMotion ? 1.0 : _logoSweep.value;
    final isCompact = screenWidth < 380;

    final panelMatrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX((1 - panelV) * 0.14);

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        // Subtle radial aura behind the character showcase
        Positioned(
          bottom: 18,
          child: Opacity(
            opacity: panelV * 0.85,
            child: Container(
              width: isCompact ? 230 : 280,
              height: isCompact ? 230 : 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ZyluColors.primaryRed.withValues(alpha: 0.14),
                    const Color(0xFFFFBFC6).withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // Main White Character Panel + Female Character (exact asset, never distorted)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 18 : 26,
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Opacity(
              opacity: panelV,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: panelMatrix,
                child: Transform.scale(
                  scale: 0.90 + (0.10 * panelV),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.95),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ZyluColors.primaryRed
                              .withValues(alpha: 0.12 * panelV),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06 * panelV),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Opacity(
                      opacity: charV,
                      child: Transform.translate(
                        offset: Offset(0, (36 * (1 - charV)) + floatY),
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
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
                            // Glowing tablet screen effect + light reflection sheen
                            Positioned(
                              left: 34,
                              bottom: 38,
                              width: 96,
                              height: 60,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: (0.18 +
                                          math.sin(sweep * math.pi) * 0.34)
                                      .clamp(0.0, 0.45) *
                                      charV,
                                  child: Transform.rotate(
                                    angle: -0.45,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(99),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            Colors.white,
                                            Color(0xFFFFD6DA),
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
            ),
          ),
        ),

        // Floating Glassmorphism Card 1 (Upper-Left above character): Active 5+ Yrs Badge
        Positioned(
          left: 2,
          bottom: isCompact ? 245 : 300,
          child: _buildFloatingGlassCard(
            progress: floatV,
            floatOffset:
                reduceMotion ? 0.0 : math.sin((t + 0.15) * math.pi * 2) * 4.5,
            tilt: -0.04,
            icon: Icons.verified_rounded,
            iconColor: ZyluColors.eligibleGreen,
            title: '5+ Yrs',
            subtitle: 'Active',
            compact: isCompact,
          ),
        ),

        // Floating Glassmorphism Card 2 (Upper-Right beside/above character): Team Sync
        Positioned(
          right: 2,
          bottom: isCompact ? 215 : 265,
          child: _buildFloatingGlassCard(
            progress: floatV,
            floatOffset:
                reduceMotion ? 0.0 : math.cos((t + 0.35) * math.pi * 2) * 4.5,
            tilt: 0.04,
            icon: Icons.groups_rounded,
            iconColor: ZyluColors.primaryRed,
            title: 'Team',
            subtitle: 'Stronger',
            compact: isCompact,
          ),
        ),

        // Floating Animated Org Icon Pill (Bottom-Left)
        Positioned(
          left: 8,
          bottom: isCompact ? 32 : 46,
          child: _buildFloatingIconOrb(
            progress: floatV,
            floatOffset:
                reduceMotion ? 0.0 : math.sin((t + 0.55) * math.pi * 2) * 4.0,
            icon: Icons.badge_rounded,
            color: ZyluColors.textPrimary,
          ),
        ),

        // Floating Animated Analytics/Org Icon Pill (Bottom-Right)
        Positioned(
          right: 8,
          bottom: isCompact ? 50 : 68,
          child: _buildFloatingIconOrb(
            progress: floatV,
            floatOffset:
                reduceMotion ? 0.0 : math.cos((t + 0.75) * math.pi * 2) * 4.0,
            icon: Icons.hub_rounded,
            color: ZyluColors.primaryRed,
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingGlassCard({
    required double progress,
    required double floatOffset,
    required double tilt,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool compact,
  }) {
    final v = progress.clamp(0.0, 1.0);
    return IgnorePointer(
      child: Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (18 * (1 - v)) + floatOffset),
          child: Transform.rotate(
            angle: tilt,
            child: Transform.scale(
              scale: 0.78 + (0.22 * progress),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 10,
                      vertical: compact ? 6 : 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.92),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: compact ? 22 : 26,
                          height: compact ? 22 : 26,
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            icon,
                            size: compact ? 13 : 15,
                            color: iconColor,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: ZyluColors.textPrimary,
                                fontSize: compact ? 9.5 : 10.5,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              subtitle,
                              style: TextStyle(
                                color: ZyluColors.textSecondary,
                                fontSize: compact ? 8.0 : 8.8,
                                fontWeight: FontWeight.w500,
                                height: 1.15,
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
        ),
      ),
    );
  }

  Widget _buildFloatingIconOrb({
    required double progress,
    required double floatOffset,
    required IconData icon,
    required Color color,
  }) {
    final v = progress.clamp(0.0, 1.0);
    return IgnorePointer(
      child: Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (14 * (1 - v)) + floatOffset),
          child: Transform.scale(
            scale: 0.7 + (0.3 * progress),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.82),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.95),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoEnergyRingPainter extends CustomPainter {
  _LogoEnergyRingPainter({
    required this.progress,
    required this.opacity,
  });

  final double progress;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.01) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.48;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = SweepGradient(
        startAngle: progress * math.pi * 4,
        endAngle: (progress * math.pi * 4) + math.pi * 2,
        colors: [
          Colors.transparent,
          ZyluColors.primaryRed.withValues(alpha: 0.42 * opacity),
          Colors.white.withValues(alpha: 0.72 * opacity),
          Colors.transparent,
        ],
      ).createShader(rect);

    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _LogoEnergyRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}

class _CinematicBackdropPainter extends CustomPainter {
  _CinematicBackdropPainter({
    required this.progress,
    required this.energyProgress,
  });

  final double progress;
  final double energyProgress;

  static const List<Offset> _particleSeeds = <Offset>[
    Offset(0.10, 0.14),
    Offset(0.22, 0.28),
    Offset(0.36, 0.10),
    Offset(0.54, 0.22),
    Offset(0.70, 0.09),
    Offset(0.86, 0.26),
    Offset(0.16, 0.42),
    Offset(0.64, 0.36),
    Offset(0.90, 0.46),
    Offset(0.46, 0.34),
    Offset(0.30, 0.48),
    Offset(0.78, 0.42),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    final shift = math.sin(progress * math.pi * 2) * 0.07;

    // Transition smoothly from the uploaded rose-pink starburst opening (0..0.38)
    // to the clean soft-blush brand composition (0.38..1.0) so black text stays crisp.
    final openBlend = (progress / 0.38).clamp(0.0, 1.0);
    final c0 = Color.lerp(
      const Color(0xFFE77895),
      const Color(0xFFFFB5BF),
      openBlend,
    )!;
    final c1 = Color.lerp(
      const Color(0xFFF39CB3),
      const Color(0xFFFFD4DB),
      openBlend,
    )!;
    final c2 = Color.lerp(
      const Color(0xFFDC6A8B),
      const Color(0xFFFFEAED),
      openBlend,
    )!;
    final c3 = Color.lerp(
      const Color(0xFFBD4E70),
      ZyluColors.background,
      openBlend,
    )!;

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-0.22 + shift, -1.0),
        end: Alignment(0.22 - shift, 0.78),
        colors: [c0, c1, c2, c3],
        stops: const [0.0, 0.28, 0.56, 0.86],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Central luminous radial starburst from uploaded reference
    final burstY = size.height * (0.44 - (0.28 * openBlend));
    final burstCenter = Offset(size.width * 0.5, burstY);
    final burstStrength = (1.0 - (openBlend * 0.58)).clamp(0.32, 1.0);
    final burstRadius = size.width * (0.72 - (0.18 * openBlend));
    final burstPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.90 * burstStrength),
          const Color(0xFFFFD1DC).withValues(alpha: 0.55 * burstStrength),
          const Color(0xFFFF9BB2).withValues(alpha: 0.22 * burstStrength),
          Colors.transparent,
        ],
        stops: const [0.0, 0.18, 0.48, 1.0],
      ).createShader(Rect.fromCircle(center: burstCenter, radius: burstRadius));
    canvas.drawCircle(burstCenter, burstRadius, burstPaint);

    // Sweeping curved pink/white light ribbons + diagonal laser streak
    final ribbonAlpha = (1.0 - (openBlend * 0.65)).clamp(0.22, 1.0);
    final ribbonShift = (progress - 0.5) * size.height * 0.16;

    final arcGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = const Color(0xFFFFCFE0).withValues(alpha: 0.45 * ribbonAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final arcCore = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = Colors.white.withValues(alpha: 0.85 * ribbonAlpha);

    final sweepArc = Path()
      ..moveTo(-20, size.height * 0.54 + ribbonShift)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.48 + ribbonShift * 0.4,
        size.width + 20,
        size.height * 0.26 - ribbonShift * 0.5,
      );
    canvas.drawPath(sweepArc, arcGlow);
    canvas.drawPath(sweepArc, arcCore);

    final laserGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = const Color(0xFFFFB8CE).withValues(alpha: 0.55 * ribbonAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final laserCore = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.white.withValues(alpha: 0.90 * ribbonAlpha);
    final laserStart = Offset(-20, size.height * 0.58 - ribbonShift * 0.4);
    final laserEnd = Offset(size.width + 20, size.height * 0.82 - ribbonShift);
    canvas.drawLine(laserStart, laserEnd, laserGlow);
    canvas.drawLine(laserStart, laserEnd, laserCore);

    // Expanding glowing circular energy rings in upper-center
    final energyCenter = Offset(size.width * 0.5, size.height * 0.14);
    for (int r = 0; r < 2; r++) {
      final ringT = (energyProgress - r * 0.18).clamp(0.0, 1.0);
      if (ringT <= 0.0) continue;
      final radius = (size.width * 0.14) + (size.width * 0.52 * ringT);
      final ringAlpha = (1.0 - ringT) * 0.36;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: ringAlpha);
      canvas.drawCircle(energyCenter, radius, ringPaint);
    }

    // Moving pink and white diagonal light streaks (parallax)
    final streakOffset = (progress - 0.5) * size.width * 0.34;
    final streakPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.30),
          const Color(0xFFFF9AA7).withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(bgRect);

    final mainRay = Path()
      ..moveTo(size.width * 0.16 + streakOffset, 0)
      ..lineTo(size.width * 0.36 + streakOffset, 0)
      ..lineTo(size.width * 0.68 + streakOffset, size.height * 0.56)
      ..lineTo(size.width * 0.44 + streakOffset, size.height * 0.56)
      ..close();
    canvas.drawPath(mainRay, streakPaint);

    // 3D depth parallax glowing bokeh particles
    for (int i = 0; i < _particleSeeds.length; i++) {
      final seed = _particleSeeds[i];
      final speed = 0.08 + (i % 3) * 0.04;
      final yDrift = ((seed.dy - (progress * speed)) % 0.62);
      final xParallax = math.sin((progress * math.pi * 2) + i) * 7.0;
      final cx = (seed.dx * size.width) + xParallax;
      final cy = yDrift * size.height;
      final pulse =
          0.32 + (0.48 * (0.5 + 0.5 * math.sin((progress * math.pi * 2) + i)));
      final radius = i % 4 == 0 ? 5.5 : (2.0 + (i % 3) * 1.2);

      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: pulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, i % 4 == 0 ? 6 : 3);
      canvas.drawCircle(Offset(cx, cy), radius, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.energyProgress != energyProgress;
}

class _SplashWavePainter extends CustomPainter {
  _SplashWavePainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final waveOffset = math.sin(phase * math.pi * 2) * 8.0;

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

    // Glowing light trail along red wave crest
    final sweepPos = (phase * 1.35).clamp(0.0, 1.0);
    final sweepPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: [
          (sweepPos - 0.16).clamp(0.0, 1.0),
          sweepPos,
          (sweepPos + 0.16).clamp(0.0, 1.0),
        ],
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.68),
          Colors.white.withValues(alpha: 0.08),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;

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
