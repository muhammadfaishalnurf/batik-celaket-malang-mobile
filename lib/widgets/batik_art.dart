import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shared/models/models.dart';

/// Motif batik yang digambar lewat kode. Dipakai sebagai gambar cadangan
/// sampai foto asli diletakkan di assets/images/.
class MotifPainter extends CustomPainter {
  final Motif motif;
  const MotifPainter(this.motif);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    switch (motif) {
      case Motif.sekarJagad:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF3B2A22));
        final rnd = math.Random(5);
        const cols = [Color(0xFF1F3A5F), Color(0xFFB5651D), Color(0xFFD9A441), Color(0xFF6B4423), Color(0xFFE8D5A8)];
        for (var i = 0; i < 46; i++) {
          final p = Paint()..color = cols[rnd.nextInt(cols.length)].withValues(alpha: 0.55 + rnd.nextDouble() * 0.4);
          canvas.drawCircle(
            Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
            math.min(w, h) * (0.04 + rnd.nextDouble() * 0.1),
            p,
          );
        }
        break;
      case Motif.megaMendung:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFB5651D));
        final dark = Paint()
          ..color = const Color(0xFF7A3E12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.03;
        final light = Paint()
          ..color = const Color(0xFFE0A050)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02;
        final cell = w / 3;
        for (var gx = 0; gx < 4; gx++) {
          for (var gy = 0; gy < 4; gy++) {
            final c = Offset(gx * cell, gy * cell + (gx.isOdd ? cell / 2 : 0));
            for (var k = 1; k <= 3; k++) {
              canvas.drawArc(Rect.fromCircle(center: c, radius: cell * 0.18 * k), math.pi, math.pi, false, k.isOdd ? dark : light);
            }
          }
        }
        break;
      case Motif.parang:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1E1410));
        final line = Paint()
          ..color = const Color(0xFFD9B35A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.035
          ..strokeCap = StrokeCap.round;
        canvas.translate(w / 2, h / 2);
        canvas.rotate(-math.pi / 6);
        final span = math.max(w, h) * 1.5;
        final gap = w * 0.16;
        for (double y = -span; y < span; y += gap) {
          final path = Path()..moveTo(-span, y);
          for (double x = -span; x < span; x += gap * 1.2) {
            path.quadraticBezierTo(x + gap * 0.3, y - gap * 0.45, x + gap * 0.6, y);
            path.quadraticBezierTo(x + gap * 0.9, y + gap * 0.45, x + gap * 1.2, y);
          }
          canvas.drawPath(path, line);
        }
        break;
      case Motif.kawung:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFC99A3C));
        final ring = Paint()
          ..color = const Color(0xFF6B4A12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022;
        final c = w / 4;
        for (var gx = 0; gx < 5; gx++) {
          for (var gy = 0; gy < 5; gy++) {
            final o = Offset(gx * c, gy * c);
            canvas.drawCircle(Offset(o.dx - c * 0.25, o.dy), c * 0.4, ring);
            canvas.drawCircle(Offset(o.dx + c * 0.25, o.dy), c * 0.4, ring);
            canvas.drawCircle(Offset(o.dx, o.dy - c * 0.25), c * 0.4, ring);
            canvas.drawCircle(Offset(o.dx, o.dy + c * 0.25), c * 0.4, ring);
            canvas.drawCircle(o, c * 0.05, Paint()..color = const Color(0xFF6B4A12));
          }
        }
        break;
      case Motif.truntum:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF5A3A1E));
        final star = Paint()..color = const Color(0xFFE2B85A);
        final c = w / 5;
        for (var gx = 0; gx < 6; gx++) {
          for (var gy = 0; gy < 6; gy++) {
            final o = Offset(gx * c + (gy.isOdd ? c / 2 : 0), gy * c);
            final r = c * 0.2;
            final path = Path()
              ..moveTo(o.dx, o.dy - r)
              ..lineTo(o.dx + r * 0.3, o.dy - r * 0.3)
              ..lineTo(o.dx + r, o.dy)
              ..lineTo(o.dx + r * 0.3, o.dy + r * 0.3)
              ..lineTo(o.dx, o.dy + r)
              ..lineTo(o.dx - r * 0.3, o.dy + r * 0.3)
              ..lineTo(o.dx - r, o.dy)
              ..lineTo(o.dx - r * 0.3, o.dy - r * 0.3)
              ..close();
            canvas.drawPath(path, star);
          }
        }
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MotifPainter old) => old.motif != motif;
}

/// Memuat gambar dari assets; jika file belum ada, tampilkan [fallback].
class AssetOrFallback extends StatelessWidget {
  final String asset;
  final Widget fallback;
  final BoxFit fit;
  const AssetOrFallback({super.key, required this.asset, required this.fallback, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  final BoxFit fit;
  final String? imageUrl;
  const ProductImage({super.key, required this.product, this.fit = BoxFit.cover, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final sourceUrl = imageUrl ?? product.imageUrl;
    if (sourceUrl != null && sourceUrl.isNotEmpty) {
      return Image.network(
        sourceUrl,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _motifFallback(product),
      );
    }
    return AssetOrFallback(
      asset: product.image,
      fit: fit,
      fallback: _motifFallback(product),
    );
  }
}

Widget _motifFallback(Product product) => Stack(
      fit: StackFit.expand,
      children: [
        Container(color: product.tone),
        Opacity(opacity: 0.28, child: CustomPaint(painter: MotifPainter(product.motif))),
        const Center(child: Icon(Icons.checkroom_outlined, size: 44, color: Color(0xCCFFFFFF))),
      ],
    );

class MotifCircle extends StatelessWidget {
  final Category category;
  final double size;
  const MotifCircle({super.key, required this.category, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: BC.gold, width: 1.6)),
      child: ClipOval(
        child: category.imageUrl != null
            ? Image.network(
                category.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    CustomPaint(painter: MotifPainter(category.motif), size: Size.infinite),
              )
            : AssetOrFallback(
                asset: category.asset,
                fallback: CustomPaint(painter: MotifPainter(category.motif), size: Size.infinite),
              ),
      ),
    );
  }
}
