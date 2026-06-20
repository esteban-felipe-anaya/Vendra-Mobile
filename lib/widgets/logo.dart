import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Vendra mark — rounded indigo square with the white "V"→arrow.
class VendraMark extends StatelessWidget {
  const VendraMark({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: VendraTokens.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(painter: _VPainter()),
    );
  }
}

class _VPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 256;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 26 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final p1 = Path()
      ..moveTo(70 * s, 74 * s)
      ..lineTo(122 * s, 182 * s)
      ..lineTo(150 * s, 124 * s);
    final p2 = Path()
      ..moveTo(150 * s, 124 * s)
      ..cubicTo(168 * s, 88 * s, 176 * s, 72 * s, 198 * s, 58 * s);
    final p3 = Path()
      ..moveTo(166 * s, 56 * s)
      ..lineTo(202 * s, 50 * s)
      ..lineTo(196 * s, 86 * s);
    canvas..drawPath(p1, paint)..drawPath(p2, paint)..drawPath(p3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VendraWordmark extends StatelessWidget {
  const VendraWordmark({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      VendraMark(size: size),
      SizedBox(width: size * 0.3),
      Text('Vendra',
          style: TextStyle(
            fontSize: size * 0.7,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: VendraTokens.n900,
          )),
    ]);
  }
}
