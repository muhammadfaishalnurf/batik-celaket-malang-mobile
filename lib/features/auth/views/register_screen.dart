import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/widgets/store_logo.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/auth/views/login_screen.dart';
import 'package:batik_celaket/features/shell/views/main_shell.dart';
import 'package:batik_celaket/features/auth/views/welcome_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _agree = false;
  bool _loading = false;
  String? _formError;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Map<String, String> _validate() {
    final e = <String, String>{};
    if (_nama.text.trim().length < 3) {
      e['nama'] = 'Nama lengkap minimal 3 karakter.';
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) {
      e['email'] = 'Format email tidak valid.';
    }
    final p = _password.text;
    if (p.length < 8) {
      e['password'] = 'Kata sandi minimal 8 karakter.';
    } else if (!RegExp(r'[A-Za-z]').hasMatch(p) || !RegExp(r'\d').hasMatch(p)) {
      e['password'] = 'Harus mengandung huruf dan angka.';
    }
    if (_konfirmasi.text != p) {
      e['konfirmasi'] = 'Konfirmasi kata sandi tidak sama.';
    }
    return e;
  }

  Future<void> _submit() async {
    final errors = _validate();
    setState(() {
      _errors = errors;
      _formError = null;
    });
    if (errors.isNotEmpty) return;
    if (!_agree) {
      setState(
          () => _formError = 'Setujui Syarat dan Ketentuan untuk melanjutkan.');
      return;
    }
    setState(() => _loading = true);
    final err = await context
        .read<AuthViewModel>()
        .register(_nama.text, _email.text, _password.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _formError = err;
      });
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BC.tan,
      body: SafeArea(
        child: Column(
          children: [
            BcTopBar(
                trailing: MenuIconButton(onTap: () => showAuthMenu(context))),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
                child: Column(
                  children: [
                    const StoreLogo(
                        size: 108, color: BC.goldLight, background: BC.brown),
                    const SizedBox(height: 4),
                    Text('Batik Celaket', style: serif(29, w: FontWeight.w700)),
                    const SizedBox(height: 18),
                    BcField(
                        controller: _nama,
                        hint: 'Nama Lengkap',
                        icon: Icons.person_outline,
                        errorText: _errors['nama'],
                        action: TextInputAction.next),
                    const SizedBox(height: 12),
                    BcField(
                        controller: _email,
                        hint: 'Email',
                        icon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                        errorText: _errors['email'],
                        action: TextInputAction.next),
                    const SizedBox(height: 12),
                    BcField(
                        controller: _password,
                        hint: 'Kata Sandi',
                        icon: Icons.lock_outline,
                        obscure: true,
                        errorText: _errors['password'],
                        action: TextInputAction.next),
                    const SizedBox(height: 12),
                    BcField(
                        controller: _konfirmasi,
                        hint: 'Konfirmasi Kata Sandi',
                        icon: Icons.lock_outline,
                        obscure: true,
                        errorText: _errors['konfirmasi'],
                        action: TextInputAction.done,
                        onSubmitted: (_) => _submit()),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: Checkbox(
                            value: _agree,
                            onChanged: (v) =>
                                setState(() => _agree = v ?? false),
                            activeColor: BC.gold,
                            checkColor: BC.ink,
                            side: const BorderSide(
                                color: Color(0xFFDCCDAE), width: 1.4),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('Syarat dan Ketentuan', style: sans(12.5)),
                      ],
                    ),
                    if (_formError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: BC.dangerBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE8C2B5)),
                        ),
                        child: Text(_formError!,
                            style: sans(12.5, color: BC.danger)),
                      ),
                    ],
                    const SizedBox(height: 14),
                    BcButton(
                        label: 'DAFTAR',
                        radius: 6,
                        loading: _loading,
                        onPressed: _submit),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Sudah punya akun?  ',
                            style: sans(12.5, color: BC.muted)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen())),
                          child: Text('Masuk',
                              style: sans(12.5,
                                  w: FontWeight.w700,
                                  color: const Color(0xFFB98A1B))),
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
