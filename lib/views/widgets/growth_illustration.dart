import 'package:flutter/material.dart';

class GrowthIllustration extends StatelessWidget {
  const GrowthIllustration({super.key, this.size = 150});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: size * .9,
            height: size * .9,
            decoration: const BoxDecoration(
              color: Color(0xFFE5EEE5),
              shape: BoxShape.circle,
            ),
          ),
          CustomPaint(
              size: Size(size * .72, size * .72), painter: _PlantPainter()),
          Positioned(
            bottom: size * .12,
            child: Container(
              width: size * .34,
              height: size * .08,
              decoration: BoxDecoration(
                color: const Color(0xFFF28C78),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(size * .15),
                  top: Radius.circular(size * .035),
                ),
              ),
            ),
          ),
        ]),
      );
}

class _PlantPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stem = Paint()
      ..color = const Color(0xFF145C4A)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final leaf = Paint()..color = const Color(0xFF6F9B7E);
    final darkLeaf = Paint()..color = const Color(0xFF145C4A);
    final x = size.width / 2;
    final base = size.height * .83;
    canvas.drawLine(Offset(x, base), Offset(x, size.height * .28), stem);
    canvas.drawLine(
        Offset(x, size.height * .62), Offset(x * .56, size.height * .42), stem);
    canvas.drawLine(
        Offset(x, size.height * .5), Offset(x * 1.42, size.height * .31), stem);
    _drawLeaf(canvas, Offset(x * .56, size.height * .42), Offset(-1, -1), leaf);
    _drawLeaf(
        canvas, Offset(x * 1.42, size.height * .31), Offset(1, -1), darkLeaf);
    _drawLeaf(canvas, Offset(x, size.height * .28), Offset(-.2, -1), leaf);
    _drawLeaf(canvas, Offset(x, size.height * .55), Offset(1, -.6), leaf);
  }

  void _drawLeaf(Canvas canvas, Offset origin, Offset direction, Paint paint) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(direction.dx < 0 ? -.55 : .55);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -10), width: 13, height: 25),
        paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
