import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'profile_screen.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _savingProfile = false;

  Future<void> _editProfile(
    AuthViewModel auth, {
    required bool editName,
    required bool editContact,
  }) async {
    final user = auth.user;
    if (user == null || _savingProfile) return;
    final name = TextEditingController(text: user.namaLengkap);
    final email = TextEditingController(text: user.email);
    final phone = TextEditingController(text: user.phone ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(editName ? 'Ubah Nama' : 'Ubah Data Kontak'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (editName)
                    TextFormField(
                      controller: name,
                      autofocus: true,
                      maxLength: 100,
                      decoration:
                          const InputDecoration(labelText: 'Nama lengkap'),
                      validator: (value) =>
                          value == null || value.trim().length < 3
                              ? 'Nama minimal 3 karakter.'
                              : null,
                    ),
                  if (editContact) ...[
                    TextFormField(
                      controller: email,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) {
                        final candidate = value?.trim() ?? '';
                        return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(candidate)
                            ? null
                            : 'Format email tidak valid.';
                      },
                    ),
                    TextFormField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      maxLength: 30,
                      decoration: const InputDecoration(
                        labelText: 'Nomor telepon (opsional)',
                      ),
                      validator: (value) {
                        final candidate = value?.trim() ?? '';
                        if (candidate.isEmpty ||
                            RegExp(r'^[+0-9][0-9+(). -]{7,29}$')
                                .hasMatch(candidate)) {
                          return null;
                        }
                        return 'Nomor telepon tidak valid.';
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved != true || !mounted) {
      name.dispose();
      email.dispose();
      phone.dispose();
      return;
    }

    setState(() => _savingProfile = true);
    final result = await auth.updateProfile(
      name: name.text.trim(),
      email: email.text.trim(),
      phone: phone.text.trim(),
    );
    name.dispose();
    email.dispose();
    phone.dispose();
    if (!mounted) return;
    setState(() => _savingProfile = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.ok ? 'Profil berhasil diperbarui.' : result.firstError,
        ),
      ),
    );
  }

  Future<void> _explainPasswordSetup() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verifikasi kata sandi'),
        content: const Text(
          'Perubahan kata sandi akan memakai kode OTP melalui Firebase. '
          'Project Firebase belum dikonfigurasi, jadi fitur ini belum dapat mengirim kode.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;
    final name = user?.namaLengkap ?? 'Pelanggan';
    final email = user?.email ?? '-';
    final phone = user?.phone ?? 'Nomor telepon belum ditambahkan';
    return Scaffold(
      backgroundColor: BC.page,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BcTopBar(
              trailing: CircleIconButton(
                icon: Icons.person_outline,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: BC.ink),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pengaturan Akun',
                                style: serif(18, w: FontWeight.w700)),
                            Text('Kelola nama, email, dan nomor telepon.',
                                style: sans(11.5, color: BC.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 18,
                    child: Row(
                      children: [
                        ProfileAvatar(
                            initials: user?.initials ?? 'BC', size: 66),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: serif(17, w: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sans(11.5, color: BC.muted)),
                              const SizedBox(height: 6),
                              const GoldPill(
                                icon: Icons.verified_outlined,
                                text: 'AKUN PELANGGAN',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Informasi Akun', style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  MenuCard(children: [
                    MenuTile(
                      icon: Icons.person_outline,
                      title: 'Ubah Nama',
                      subtitle: name,
                      onTap: _savingProfile
                          ? () {}
                          : () => _editProfile(
                                auth,
                                editName: true,
                                editContact: false,
                              ),
                    ),
                    MenuTile(
                      icon: Icons.mail_outline,
                      title: 'Ubah Data Kontak',
                      subtitle: '$email • $phone',
                      onTap: _savingProfile
                          ? () {}
                          : () => _editProfile(
                                auth,
                                editName: false,
                                editContact: true,
                              ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Text('Keamanan', style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  MenuCard(children: [
                    MenuTile(
                      icon: Icons.vpn_key_outlined,
                      title: 'Ubah Kata Sandi',
                      subtitle: 'Verifikasi kode OTP melalui email atau SMS',
                      onTap: _explainPasswordSetup,
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Batik Celaket • Versi 1.6.0',
                      style: sans(11, color: BC.muted),
                    ),
                  ),
                ],
              ),
            ),
            const BcBottomNav(current: null),
          ],
        ),
      ),
    );
  }
}
