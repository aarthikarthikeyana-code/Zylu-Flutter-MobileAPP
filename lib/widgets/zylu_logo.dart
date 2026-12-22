import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';

/// Official Zylu brand logo rendered cleanly on white surfaces.
class ZyluLogo extends StatelessWidget {
  const ZyluLogo({
    super.key,
    this.scale = 1.0,
    this.showWordmark = true,
  });

  final double scale;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final height = 46 * scale;

    return Image.asset(
      'assets/images/zylu_official_logo.png',
      height: height,
      fit: BoxFit.contain,
      color: ZyluColors.textPrimary,
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (_, __, ___) => Text(
        'Zylu',
        style: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 32 * scale,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.0 * scale,
        ),
      ),
    );
  }
}
