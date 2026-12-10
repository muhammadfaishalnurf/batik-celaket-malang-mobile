import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/config.dart';
import 'package:batik_celaket/features/store_logo/viewmodels/store_logo_viewmodel.dart';
import 'package:batik_celaket/widgets/batik_mark.dart';

class StoreLogo extends StatelessWidget {
  final double size;
  final Color color;
  final Color? background;
  final bool circle;

  const StoreLogo({
    super.key,
    this.size = 48,
    this.color = const Color(0xFFF2D27A),
    this.background,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoUrl = context.watch<StoreLogoViewModel>().logoUrl;
    final fallback = BatikMark(
      size: size,
      color: color,
      background: background,
      circle: circle,
    );
    if (logoUrl == null) return fallback;

    final image = Image.network(
      resolveStoreLogoUrl(logoUrl),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, error, stackTrace) {
        debugPrint('Gagal menampilkan logo toko: $error');
        return fallback;
      },
    );
    return circle
        ? ClipOval(child: image)
        : ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.24),
            child: image,
          );
  }

  String resolveStoreLogoUrl(String path) {
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) return path;
    return Uri.parse(AppConfig.apiUrl).resolve(path).toString();
  }
}
