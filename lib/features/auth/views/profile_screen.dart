import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/auth/views/account_settings_screen.dart';
import 'package:batik_celaket/features/auth/views/welcome_screen.dart';
import 'package:batik_celaket/features/account/views/addresses_screen.dart';
import 'package:batik_celaket/features/account/views/favorites_screen.dart';
import 'package:batik_celaket/features/orders/models/order.dart';
import 'package:batik_celaket/features/orders/views/orders_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: BC.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Keluar dari akun?', style: serif(19, w: FontWeight.w700)),
        content: Text(
            'Anda perlu masuk lagi untuk melihat pesanan dan checkout.',
            style: sans(13, color: BC.muted, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text('Batal',
                  style: sans(13, w: FontWeight.w700, color: BC.muted))),
          TextButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text('Keluar',
                  style: sans(13, w: FontWeight.w700, color: BC.danger))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AuthViewModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()), (r) => false);
  }

  void _openOrders(BuildContext context, [OrderStatus? filter]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrdersScreen(initialFilter: filter),
      ),
    );
  }

  Future<void> _contactUs(BuildContext context) async {
    final uri = Uri.https('wa.me', '/6281334585892');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final orders = context.watch<OrdersViewModel>();
    final name = user?.namaLengkap ?? 'Pelanggan';
    final email = user?.email ?? '-';
    return Scaffold(
      backgroundColor: BC.page,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BcTopBar(
                trailing:
                    CircleIconButton(icon: Icons.person_outline, onTap: () {})),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Profil Saya',
                                style: serif(25, w: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text('Kelola akun dan kebutuhan belanjamu.',
                                style: sans(12, color: BC.muted)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const AccountSettingsScreen())),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD9B968)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.edit_outlined,
                                  size: 15, color: BC.gold),
                              const SizedBox(width: 6),
                              Text('Edit', style: sans(12, w: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BcCard(
                    radius: 18,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ProfileAvatar(
                            initials: user?.initials ?? 'BC', size: 74),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: serif(17, w: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sans(11.5, color: BC.muted)),
                              Text(
                                  user?.phone ??
                                      'Nomor telepon belum ditambahkan',
                                  style: sans(11.5, color: BC.muted)),
                              const SizedBox(height: 6),
                              const GoldPill(
                                  icon: Icons.local_florist_outlined,
                                  text: 'MEMBER SEKAR'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Aktivitas Belanja',
                      style: serif(18, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 18,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _Stat(
                              icon: Icons.inventory_2_outlined,
                              value: '${orders.total}',
                              label: 'Pesanan',
                              onTap: () => _openOrders(context),
                            ),
                            _Stat(
                              icon: Icons.payments_outlined,
                              value:
                                  '${orders.orders.where((o) => o.status == OrderStatus.menungguPembayaran).length}',
                              label: 'Belum Bayar',
                              onTap: () => _openOrders(
                                  context, OrderStatus.menungguPembayaran),
                            ),
                          ],
                        ),
                        const Divider(height: 18, color: BC.border),
                        Row(
                          children: [
                            _Stat(
                              icon: Icons.local_shipping_outlined,
                              value: '${orders.shippingCount}',
                              label: 'Dikirim',
                              onTap: () =>
                                  _openOrders(context, OrderStatus.dikirim),
                            ),
                            _Stat(
                              icon: Icons.check_circle_outline,
                              value:
                                  '${orders.orders.where((o) => o.status == OrderStatus.selesai).length}',
                              label: 'Selesai',
                              onTap: () =>
                                  _openOrders(context, OrderStatus.selesai),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SectionHeader(
                      title: 'Alamat Tersimpan',
                      size: 18,
                      action: 'Kelola',
                      onAction: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const AddressesScreen()),
                          )),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 18,
                    padding: EdgeInsets.zero,
                    child: MenuTile(
                      icon: Icons.location_on_outlined,
                      title: 'Kelola alamat pengiriman',
                      subtitle: 'Tambah, ubah, atau pilih alamat utama',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const AddressesScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Akun & Pembayaran',
                      style: serif(18, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  MenuCard(children: [
                    MenuTile(
                      icon: Icons.assignment_outlined,
                      title: 'Pesanan Saya',
                      subtitle:
                          '${orders.total} pesanan • ${orders.shippingCount} sedang dikirim',
                      onTap: () => _openOrders(context),
                    ),
                    MenuTile(
                      icon: Icons.favorite_border,
                      title: 'Produk Favorit',
                      subtitle: 'Lihat dan kelola produk tersimpan',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const FavoritesScreen()),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 22),
                  Text('Bantuan', style: serif(18, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  MenuCard(children: [
                    MenuTile(
                      icon: Icons.headset_mic_outlined,
                      title: 'Hubungi Kami',
                      subtitle: 'WhatsApp • Setiap hari, 08.00-20.00',
                      onTap: () => _contactUs(context),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  BcButton(
                    label: 'Keluar dari Akun',
                    style: BcButtonStyle.dangerOutline,
                    leadingIcon: Icons.logout,
                    radius: 26,
                    height: 50,
                    fontSize: 14,
                    onPressed: () => _logout(context),
                  ),
                  const SizedBox(height: 14),
                  Center(
                      child: Text('Batik Celaket • Versi 1.6.0',
                          style: sans(11, color: BC.muted))),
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

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            children: [
              Icon(icon, size: 21, color: BC.gold),
              const SizedBox(height: 6),
              Text(value, style: sans(13, w: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sans(10, color: BC.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar bulat berbingkai emas (inisial nama).
class ProfileAvatar extends StatelessWidget {
  final String initials;
  final double size;
  const ProfileAvatar({super.key, required this.initials, this.size = 70});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          shape: BoxShape.circle, border: Border.all(color: BC.gold, width: 2)),
      child: Container(
        decoration:
            const BoxDecoration(shape: BoxShape.circle, color: BC.brown),
        alignment: Alignment.center,
        child: Text(initials,
            style: serif(size * 0.32, w: FontWeight.w700, color: BC.goldLight)),
      ),
    );
  }
}

class GoldPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const GoldPill({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: const Color(0xFFF6EFE2),
          borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: BC.gold),
          const SizedBox(width: 5),
          Text(text,
              style: sans(10,
                  w: FontWeight.w800,
                  color: const Color(0xFFB8861B),
                  spacing: 0.4)),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final List<Widget> children;
  const MenuCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return BcCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: BC.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  const MenuTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: BC.chip, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 21, color: BC.gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: sans(13.5, w: FontWeight.w700)),
                  const SizedBox(height: 1),
                  Text(subtitle,
                      style: sans(11.5, color: BC.muted, height: 1.35)),
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, size: 22, color: BC.ink),
          ],
        ),
      ),
    );
  }
}
