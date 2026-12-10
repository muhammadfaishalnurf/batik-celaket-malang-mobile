import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/widgets/store_logo.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/shell/views/main_shell.dart';
import 'register_screen.dart';
import 'package:batik_celaket/features/auth/views/welcome_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Email dan kata sandi wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err =
        await context.read<AuthViewModel>().login(_email.text, _password.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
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
                padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
                child: Column(
                  children: [
                    const StoreLogo(
                        size: 108, color: BC.goldLight, background: BC.brown),
                    const SizedBox(height: 8),
                    Text('Batik Celaket', style: serif(29, w: FontWeight.w700)),
                    const SizedBox(height: 26),
                    BcField(
                      controller: _email,
                      hint: 'Email',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      action: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    BcField(
                      controller: _password,
                      hint: 'Kata Sandi',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      action: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      suffix: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: const Color(0xFFC09A50)),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: BC.dangerBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE8C2B5)),
                        ),
                        child:
                            Text(_error!, style: sans(12.5, color: BC.danger)),
                      ),
                    ],
                    const SizedBox(height: 18),
                    BcButton(
                        label: 'MASUK',
                        radius: 6,
                        loading: _loading,
                        onPressed: _submit),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: () => showSoon(
                          context, 'Fitur reset kata sandi belum tersedia.'),
                      child: Text('Lupa Kata Sandi?',
                          style: sans(13, w: FontWeight.w500, color: BC.gold)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Belum punya akun?  ',
                            style: sans(13, color: BC.muted)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen())),
                          child: Text('Daftar',
                              style:
                                  sans(13, w: FontWeight.w700, color: BC.gold)),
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
