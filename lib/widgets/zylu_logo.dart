import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';

/// Original Zylu brand mark with a subtle 3D beveled red 'Z' emblem and bold wordmark.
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
    final markSize = 44 * scale;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12 * scale),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFF2A36),
                ZyluColors.primaryRed,
                ZyluColors.primaryRedDark,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: ZyluColors.primaryRed.withValues(alpha: 0.30),
                blurRadius: 12 * scale,
                offset: Offset(0, 5 * scale),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: Size(markSize * 0.56, markSize * 0.56),
              painter: _ZyluZPainter(),
            ),
          ),
        ),
        if (showWordmark) ...[
          SizedBox(width: 10 * scale),
          Text(
            'zylu',
            style: TextStyle(
              color: ZyluColors.textPrimary,
              fontSize: 34 * scale,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.4 * scale,
              height: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

class _ZyluZPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.14, size.height * 0.16)
      ..lineTo(size.width * 0.86, size.height * 0.16)
      ..lineTo(size.width * 0.14, size.height * 0.84)
      ..lineTo(size.width * 0.86, size.height * 0.84);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
