import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:batik_celaket/features/catalog/views/product_detail_screen.dart';
import 'batik_art.dart';
import 'common.dart';

class CategoryRow extends StatelessWidget {
  final List<Category>? items;
  final ValueChanged<Category>? onTap;
  const CategoryRow({super.key, this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogViewModel>();
    final categoriesToShow = items ?? catalog.categories;
    if (categoriesToShow.isEmpty) {
      return SizedBox(
        height: 96,
        child: Center(
          child: catalog.categoriesError == null
              ? Text('Kategori belum tersedia.',
                  style: sans(12, color: BC.muted))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(catalog.categoriesError!,
                        style: sans(11, color: BC.muted)),
                    TextButton(
                        onPressed: catalog.loadCategories,
                        child: const Text('Coba lagi')),
                  ],
                ),
        ),
      );
    }
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categoriesToShow.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final c = categoriesToShow[i];
          return GestureDetector(
            onTap: onTap == null ? null : () => onTap!(c),
            child: SizedBox(
              width: 70,
              child: Column(
                children: [
                  MotifCircle(category: c, size: 66),
                  const SizedBox(height: 8),
                  Text(c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: sans(11, w: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CatalogProductState extends StatelessWidget {
  final CatalogViewModel catalog;
  const CatalogProductState({super.key, required this.catalog});

  @override
  Widget build(BuildContext context) {
    if (catalog.loading && catalog.products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (catalog.error != null && catalog.products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(catalog.error!,
                textAlign: TextAlign.center, style: sans(13, color: BC.muted)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: catalog.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }
    if (catalog.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (catalog.error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
                child: Text(catalog.error!, style: sans(12, color: BC.muted))),
            TextButton(onPressed: catalog.load, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    return ProductGrid(items: catalog.products);
  }
}

class PromoCard extends StatelessWidget {
  const PromoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EFE2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9B968)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration:
                const BoxDecoration(color: BC.brown, shape: BoxShape.circle),
            child:
                const Icon(Icons.sell_outlined, color: BC.goldLight, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PENAWARAN SPESIAL',
                    style: sans(10,
                        w: FontWeight.w800, color: BC.gold, spacing: 0.8)),
                const SizedBox(height: 3),
                Text('Diskon 20% untuk Pembelian Pertama',
                    style: serif(15.5, w: FontWeight.w600, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product))),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BC.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(product: product),
                    Positioned(top: 8, left: 8, child: TagChip(product.tag)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: sans(12.5, w: FontWeight.w700, height: 1.3)),
            const SizedBox(height: 4),
            Text(rp(product.price),
                style: sans(12.5, w: FontWeight.w800, color: BC.gold)),
          ],
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  const ProductGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
            child: Text('Belum ada produk untuk filter ini.',
                style: sans(13, color: BC.muted))),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.70,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [for (final p in items) ProductCard(product: p)],
    );
  }
}
