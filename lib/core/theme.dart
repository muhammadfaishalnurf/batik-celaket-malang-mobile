import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna diambil dari desain Batik Celaket.
class BC {
  static const ink = Color(0xFF2E1A10); // teks utama
  static const brown = Color(0xFF4A2F1C); // logo, tag, tombol sekunder
  static const brownDeep = Color(0xFF2E1810); // tombol utama (MASUK, DAFTAR)
  static const splash = Color(0xFF3E2620); // latar welcome
  static const gold = Color(0xFFC79F1D); // harga, tab aktif, aksen
  static const goldSoft = Color(0xFFC9A257); // tombol Checkout
  static const goldLight = Color(0xFFF2D27A); // ikon logo
  static const cream = Color(0xFFFDFBF7); // app bar, kartu
  static const page = Color(0xFFF7F0E3); // latar halaman krem
  static const band = Color(0xFFF4ECDD); // pita judul halaman
  static const tan = Color(0xFFE9DFCB); // latar login/register
  static const chip = Color(0xFFF3EADA);
  static const field = Color(0xFFF5ECDD);
  static const border = Color(0xFFE6D9BD);
  static const muted = Color(0xFF8A7866);
  static const danger = Color(0xFF9B2C1F);
  static const dangerBg = Color(0xFFFFF4F1);
  static const success = Color(0xFF3F7D4E);
}

TextStyle serif(double size,
        {FontWeight w = FontWeight.w600, Color color = BC.ink, double? height, double? spacing}) =>
    GoogleFonts.playfairDisplay(
        fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: spacing);

TextStyle sans(double size,
        {FontWeight w = FontWeight.w500, Color color = BC.ink, double? height, double? spacing}) =>
    GoogleFonts.plusJakartaSans(
        fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: spacing);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BC.brown,
      primary: BC.brown,
      surface: BC.cream,
    ),
    scaffoldBackgroundColor: BC.cream,
  );
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: BC.ink, displayColor: BC.ink),
    splashColor: const Color(0x1AC79F1D),
    highlightColor: Colors.transparent,
  );
}

/// 680000 -> "Rp 680.000"
String rp(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return '${negative ? '-' : ''}Rp $buf';
}
