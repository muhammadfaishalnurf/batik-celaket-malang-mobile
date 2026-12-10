import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/catalog/views/product_detail_screen.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/common.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthViewModel>().token;
    if (token != null) await context.read<AccountViewModel>().loadFavorites(token);
  }

  Future<void> _remove(Product product) async {
    final token = context.read<AuthViewModel>().token;
    if (token == null) return;
    final response = await context
        .read<AccountViewModel>()
        .removeFavorite(product.id, token);
    if (!mounted || response.ok) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(response.firstError)));
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountViewModel>();
    return Scaffold(
      backgroundColor: BC.page,
      appBar: AppBar(
        title: Text('Produk Favorit', style: serif(19, w: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: account.favoritesLoading
            ? const Center(child: CircularProgressIndicator())
            : account.favoritesError != null
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                          child: Text(account.favoritesError!,
                              style: sans(13, color: BC.danger))),
                      Center(
                        child: TextButton(
                            onPressed: _load, child: const Text('Coba lagi')),
                      ),
                    ],
                  )
                : account.favorites.isEmpty
                    ? ListView(
                        children: [
                          const SizedBox(height: 100),
                          Center(
                              child: Text('Belum ada produk favorit.',
                                  style: sans(13, color: BC.muted))),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: account.favorites.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final product = account.favorites[index];
                          return BcCard(
                            radius: 16,
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 76,
                                  height: 76,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: ProductImage(product: product),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                            product: product),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(product.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: sans(13, w: FontWeight.w700)),
                                        const SizedBox(height: 4),
                                        Text(rp(product.price),
                                            style: sans(13,
                                                w: FontWeight.w800,
                                                color: BC.gold)),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Hapus dari favorit',
                                  onPressed: () => _remove(product),
                                  icon: const Icon(Icons.favorite,
                                      color: BC.danger),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
