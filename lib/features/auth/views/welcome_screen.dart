import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/widgets/store_logo.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/auth/views/login_screen.dart';
import 'package:batik_celaket/features/shell/views/main_shell.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: BC.splash,
        body: Column(
          children: [
            Expanded(
              flex: 4,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const StoreLogo(
                        size: 106, color: BC.goldLight, background: BC.brown),
                    const SizedBox(height: 16),
                    Text('Batik Celaket',
                        style: serif(30,
                            w: FontWeight.w500,
                            color: const Color(0xFFF6EBD0))),
                    const SizedBox(height: 6),
                    Text('WARISAN BUDAYA MALANG',
                        style: sans(11.5,
                            w: FontWeight.w500,
                            color: const Color(0xFFD9BE8A),
                            spacing: 1.6)),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                    16, 18, 16, 14 + MediaQuery.of(context).padding.bottom),
                decoration: const BoxDecoration(
                  color: Color(0xFFE3D5C2),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF7F0E3),
                          borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                  color: BC.gold, shape: BoxShape.circle)),
                          const SizedBox(width: 7),
                          Text('KOLEKSI EKSKLUSIF',
                              style:
                                  sans(10.5, w: FontWeight.w700, spacing: 0.8)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Keindahan Mahakarya\nTradisi Nusantara',
                        textAlign: TextAlign.center,
                        style: serif(25, w: FontWeight.w600, height: 1.3)),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Text(
                        'Temukan pesona motif otentik Celaket Malang yang dipadukan dengan sentuhan elegan busana modern.',
                        textAlign: TextAlign.center,
                        style: sans(12.5, color: BC.muted, height: 1.6),
                      ),
                    ),
                    const Spacer(),
                    BcButton(
                      label: 'JELAJAHI SEKARANG',
                      trailingIcon: Icons.arrow_forward,
                      radius: 12,
                      height: 50,
                      onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const MainShell())),
                    ),
                    const SizedBox(height: 10),
                    BcButton(
                      label: 'Sudah punya akun? Masuk',
                      style: BcButtonStyle.white,
                      radius: 12,
                      height: 50,
                      fontSize: 14,
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Baru di Batik Celaket? ',
                            style: sans(11.5, color: BC.muted)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen())),
                          child: Text('Daftar Akun',
                              style: sans(11.5, w: FontWeight.w600).copyWith(
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menu hamburger di halaman Login / Register.
void showAuthMenu(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: BC.cream,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.storefront_outlined, color: BC.gold),
            title:
                Text('Jelajahi koleksi', style: sans(14, w: FontWeight.w600)),
            onTap: () {
              Navigator.of(sheet).pop();
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainShell()),
                  (r) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.login, color: BC.gold),
            title: Text('Masuk', style: sans(14, w: FontWeight.w600)),
            onTap: () {
              Navigator.of(sheet).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt, color: BC.gold),
            title: Text('Daftar akun', style: sans(14, w: FontWeight.w600)),
            onTap: () {
              Navigator.of(sheet).pop();
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()));
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
