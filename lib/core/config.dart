import 'package:flutter/foundation.dart';

class AppConfig {
  /// Ganti saat run, mis. untuk HP fisik:
  /// flutter run --dart-define=API_URL=http://192.168.1.10:5000
  static const String _override = String.fromEnvironment('API_URL');

  static String get apiUrl {
    if (_override.isNotEmpty) return _override;
    if (kReleaseMode) {
      return 'https://batik-celaket-malang-backend-production.up.railway.app';
    }
    // Emulator Android mengakses komputer host lewat 10.0.2.2
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  /// true = keranjang & pesanan diisi contoh data agar tampilan sama dengan desain.
  /// Ubah ke false untuk memulai dengan keranjang & pesanan kosong.
  static const bool seedDemoData = false;

  static const int shippingCost = 20000;
}
