import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';

/// Polished circular employee avatar with subtle 3D depth and consistent styling.
class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({
    super.key,
    required this.initials,
    this.variant = 0,
    this.radius = 24,
    this.highlightEligible = false,
  });

  final String initials;
  final int variant;
  final double radius;
  final bool highlightEligible;

  static const List<List<Color>> _palettes = <List<Color>>[
    [Color(0xFFFEE2E2), Color(0xFFFECACA)],
    [Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
    [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
    [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
    [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
    [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
  ];

  static const List<Color> _foregrounds = <Color>[
    ZyluColors.primaryRed,
    Color(0xFF3730A3),
    Color(0xFF6B21A8),
    Color(0xFF0369A1),
    Color(0xFFB45309),
    ZyluColors.textPrimary,
  ];

  @override
  Widget build(BuildContext context) {
    final index = variant.abs() % _palettes.length;
    final colors = highlightEligible
        ? const [Color(0xFFDCFCE7), Color(0xFFBBF7D0)]
        : _palettes[index];
    final textColor =
        highlightEligible ? ZyluColors.eligibleGreen : _foregrounds[index];

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(
          color: highlightEligible
              ? ZyluColors.eligibleGreen.withValues(alpha: 0.45)
              : Colors.white,
          width: radius > 32 ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: highlightEligible
                ? ZyluColors.eligibleGreen.withValues(alpha: 0.24)
                : Colors.black.withValues(alpha: 0.12),
            blurRadius: radius * 0.45,
            offset: Offset(0, radius * 0.18),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.8),
            blurRadius: 2,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: textColor,
            fontSize: radius * 0.68,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }
}
