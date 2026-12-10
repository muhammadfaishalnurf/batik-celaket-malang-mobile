import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/common.dart';
import 'package:batik_celaket/widgets/home_sections.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = context.read<ShellViewModel>();
    final catalog = context.watch<CatalogViewModel>();
    return Column(
      children: [
        const BcTopBar(),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Hero(onTap: () => shell.goTo(1)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: 'Kategori Koleksi', action: 'Lihat Semua', onAction: () => shell.goTo(1)),
                    const SizedBox(height: 14),
                    CategoryRow(items: catalog.categories, onTap: (c) {
                      catalog.setCategory(c.slug ?? c.name);
                      shell.goTo(1);
                    }),
                    const SizedBox(height: 18),
                    const PromoCard(),
                    const SizedBox(height: 26),
                    SectionHeader(title: 'Produk Terbaru', action: 'Filter', onAction: () => shell.goTo(1)),
                    const SizedBox(height: 14),
                    CatalogProductState(catalog: catalog),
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

class _Hero extends StatelessWidget {
  final VoidCallback onTap;
  const _Hero({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AssetOrFallback(
            asset: 'assets/images/hero.jpg',
            fallback: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3B2418), Color(0xFF7A5230), Color(0xFF2C1A10)],
                    ),
                  ),
                ),
                Opacity(opacity: 0.14, child: CustomPaint(painter: const MotifPainter(Motif.parang))),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Color(0xB3000000)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WARISAN BUDAYA MALANG', style: sans(11, w: FontWeight.w700, color: BC.goldLight, spacing: 0.8)),
                const SizedBox(height: 4),
                Container(width: 40, height: 2, color: BC.gold),
                const Spacer(),
                Text('Koleksi Batik Terbaik dari Malang',
                    style: serif(30, w: FontWeight.w700, color: Colors.white, height: 1.2)),
                const SizedBox(height: 10),
                Text('Temukan keindahan motif batik khas Nusantara yang dipadukan dengan cita rasa modern.',
                    style: sans(13, color: const Color(0xE6FFFFFF), height: 1.5)),
                const SizedBox(height: 18),
                BcButton(
                  label: 'Lihat Koleksi',
                  trailingIcon: Icons.arrow_forward,
                  style: BcButtonStyle.gold,
                  expand: false,
                  radius: 26,
                  height: 46,
                  onPressed: onTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
