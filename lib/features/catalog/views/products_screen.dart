import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/demo/repositories/demo_data.dart';
import 'package:batik_celaket/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/widgets/home_sections.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  void _openFilter() {
    final catalog = context.read<CatalogViewModel>();
    showModalBottomSheet(
      context: context,
      backgroundColor: BC.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Produk', style: serif(20, w: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Pilih jenis batik', style: sans(12.5, color: BC.muted)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in <String?>[null, ...productTags])
                    GestureDetector(
                      onTap: () {
                        catalog.setTag(t);
                        Navigator.of(sheet).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: catalog.tag == t ? BC.gold : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: catalog.tag == t ? BC.gold : BC.border),
                        ),
                        child: Text(t ?? 'Semua', style: sans(13, w: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogViewModel>();
    final activeFilter = catalog.tag ?? catalog.category;
    return Column(
      children: [
        const BcTopBar(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 96),
            children: [
              SectionHeader(
                title: 'Kategori Koleksi',
                action: activeFilter == null ? 'Lihat Semua' : 'Hapus Filter',
                onAction: () => catalog.setCategory(null),
              ),
              const SizedBox(height: 14),
              CategoryRow(
                items: catalog.categories,
                onTap: (category) => catalog.setCategory(category.slug ?? category.name),
              ),
              const SizedBox(height: 18),
              const PromoCard(),
              const SizedBox(height: 26),
              SectionHeader(
                title: 'Produk Terbaru',
                action: activeFilter == null ? 'Filter' : 'Filter: $activeFilter',
                onAction: _openFilter,
              ),
              const SizedBox(height: 14),
              CatalogProductState(catalog: catalog),
            ],
          ),
        ),
      ],
    );
  }
}
