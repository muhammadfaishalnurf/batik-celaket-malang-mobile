import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/features/more/views/about_screen.dart';
import 'package:batik_celaket/features/cart/views/cart_screen.dart';
import 'package:batik_celaket/features/catalog/views/home_screen.dart';
import 'package:batik_celaket/features/orders/views/orders_screen.dart';
import 'package:batik_celaket/features/catalog/views/products_screen.dart';

/// Kerangka 5 tab: Beranda, Produk, Keranjang, Pesanan, Tentang Kami.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.watch<ShellViewModel>().index;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            ProductsScreen(),
            CartScreen(),
            OrdersScreen(),
            AboutScreen(),
          ],
        ),
      ),
      floatingActionButton:
          (index == 0 || index == 1) ? const ChatbotFab() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BcBottomNav(current: index),
    );
  }
}
