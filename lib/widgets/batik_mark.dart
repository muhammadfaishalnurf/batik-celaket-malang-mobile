import 'package:flutter/material.dart';

/// Logo Batik Celaket: empat lengkung emas saling bertaut di sekeliling titik pusat.
class BatikMark extends StatelessWidget {
  final double size;
  final Color color;
  final Color? background;
  final bool circle;

  const BatikMark({
    super.key,
    this.size = 48,
    this.color = const Color(0xFFF2D27A),
    this.background,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter(color, background, circle)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final Color color;
  final Color? background;
  final bool circle;
  _MarkPainter(this.color, this.background, this.circle);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    if (background != null) {
      final paint = Paint()..color = background!;
      if (circle) {
        canvas.drawCircle(Offset(s / 2, s / 2), s / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.24)),
          paint,
        );
      }
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round;
    final r = s * 0.17;
    final off = s * 0.15;
    for (final dx in [-1.0, 1.0]) {
      for (final dy in [-1.0, 1.0]) {
        canvas.drawCircle(Offset(s / 2 + dx * off, s / 2 + dy * off), r, stroke);
      }
    }
    canvas.drawCircle(Offset(s / 2, s / 2), s * 0.07, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.color != color || old.background != background || old.circle != circle;
}
