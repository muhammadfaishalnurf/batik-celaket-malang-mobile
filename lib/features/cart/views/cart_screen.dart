import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/bc_check.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/cart/views/checkout_screen.dart';
import 'package:batik_celaket/features/auth/views/login_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartViewModel>();
    final shell = context.read<ShellViewModel>();
    return Column(
      children: [
        const BcTopBar(),
        PageTitleBar(title: 'Keranjang', onBack: () => shell.goTo(0)),
        Expanded(
          child: cart.items.isEmpty
              ? _Empty(onShop: () => shell.goTo(1))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                  children: [
                    for (final item in cart.items) ...[
                      _CartItemCard(item: item),
                      const SizedBox(height: 10),
                    ],
                    BcCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      radius: 16,
                      child: Row(
                        children: [
                          BcCheck(value: cart.allSelected, onChanged: cart.setAll),
                          const SizedBox(width: 14),
                          Text('Pilih Semua', style: sans(13.5, w: FontWeight.w700)),
                          const Spacer(),
                          Text(rp(cart.subtotal), style: sans(13, w: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    BcCard(
                      radius: 16,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ringkasan Belanja', style: serif(15, w: FontWeight.w600)),
                          const SizedBox(height: 14),
                          _Row('Total harga (${cart.selectedCount} item)', rp(cart.subtotal)),
                          const SizedBox(height: 8),
                          _Row('Ongkos Kirim', rp(cart.shipping)),
                          const SizedBox(height: 8),
                          _Row('Total Pembayaran', rp(cart.total), bold: true),
                          const SizedBox(height: 16),
                          BcButton(
                            label: 'Checkout',
                            style: BcButtonStyle.goldSoft,
                            height: 46,
                            radius: 8,
                            fontSize: 14,
                            onPressed: cart.selectedItems.isEmpty
                                ? null
                                : () {
                                    if (!context.read<AuthViewModel>().isLoggedIn) {
                                      showSoon(context, 'Masuk dulu untuk melanjutkan checkout.');
                                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
                                      return;
                                    }
                                    Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => CheckoutScreen(items: cart.selectedItems)));
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String left;
  final String right;
  final bool bold;
  const _Row(this.left, this.right, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = serif(12.5, w: bold ? FontWeight.w700 : FontWeight.w500);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(left, style: style), Text(right, style: style)],
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onShop;
  const _Empty({required this.onShop});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 56, color: BC.goldSoft),
            const SizedBox(height: 14),
            Text('Keranjang masih kosong', style: serif(19, w: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Pilih batik favoritmu, lalu tambahkan ke keranjang.',
                textAlign: TextAlign.center, style: sans(13, color: BC.muted)),
            const SizedBox(height: 20),
            BcButton(label: 'Lihat Koleksi', expand: false, style: BcButtonStyle.gold, radius: 24, onPressed: onShop),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartViewModel>();
    return BcCard(
      radius: 18,
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => cart.toggle(item),
            child: SizedBox(
              width: 118,
              height: 150,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(product: item.product),
                    Positioned(top: 8, left: 8, child: TagChip(item.product.tag)),
                    if (!item.selected) Container(color: const Color(0x66FFFFFF)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(item.product.name,
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: sans(13, w: FontWeight.w700, height: 1.35)),
                      ),
                    ),
                    InkWell(
                      onTap: () => cart.remove(item),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline, size: 22, color: BC.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Ukuran ${item.size}', style: sans(12.5, color: BC.muted)),
                const SizedBox(height: 8),
                Text(rp(item.product.price), style: sans(13.5, w: FontWeight.w800, color: BC.gold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _QtyButton(icon: Icons.remove, onTap: () => cart.changeQty(item, -1)),
                    Container(
                      width: 44,
                      height: 28,
                      alignment: Alignment.center,
                      color: Colors.white,
                      child: Text('${item.qty}', style: sans(13, w: FontWeight.w700)),
                    ),
                    _QtyButton(icon: Icons.add, onTap: () => cart.changeQty(item, 1)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 28,
        color: const Color(0xFFDCDCDC),
        child: Icon(icon, size: 18, color: BC.ink),
      ),
    );
  }
}
