import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/widgets/common.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  List<Map<String, dynamic>> _images = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  Future<void> _loadGallery() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final response = await ApiClient.request('GET', '/api/store/gallery');
    if (!mounted) return;
    if (!response.ok) {
      setState(() {
        _error = response.message;
        _loading = false;
      });
      return;
    }
    final items = response.data?['items'];
    if (items is! List) {
      setState(() {
        _error = 'Format dokumentasi toko dari server tidak valid.';
        _loading = false;
      });
      return;
    }
    setState(() {
      _images = items.whereType<Map<String, dynamic>>().toList();
      _loading = false;
    });
  }

  Future<void> _openStoreMap() async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': 'Batik Tulis Celaket, Jl. Jaksa Agung Suprapto No.71B, Malang',
    });
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi toko tidak dapat dibuka.')),
      );
    }
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.https('wa.me', '/6281334585892');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final small = sans(12.5, w: FontWeight.w500, height: 1.8);
    return Column(
      children: [
        const BcTopBar(),
        const PageTitleBar(title: 'Tentang Kami'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadGallery,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                Text('Dokumentasi Batik Celaket',
                    style: serif(19, w: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  'Foto kegiatan toko dan pencapaian Batik Celaket.',
                  style: sans(12.5, color: BC.muted, height: 1.5),
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  BcCard(
                    child: Column(
                      children: [
                        Text(_error!, style: sans(12, color: BC.danger)),
                        TextButton(
                          onPressed: _loadGallery,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                else if (_images.isEmpty)
                  const _EmptyDocumentation()
                else
                  for (var index = 0; index < _images.length; index += 2)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _GalleryTile(image: _images[index])),
                          const SizedBox(width: 10),
                          Expanded(
                            child: index + 1 < _images.length
                                ? _GalleryTile(image: _images[index + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 20),
                Text('Hubungi & Kunjungi Kami',
                    style: serif(17.5, w: FontWeight.w700)),
                const SizedBox(height: 10),
                Text('Nama Toko: Batik Tulis Celaket', style: small),
                Text(
                  'Alamat: Jl. Jaksa Agung Suprapto No.71B, Samaan, Kec. Klojen, Kota Malang, Jawa Timur 65112',
                  style: small,
                ),
                Text('Telepon / WA: (0341) 368606 / +62 813-3458-5892',
                    style: small),
                Text('Email: support@batikcelaket.com', style: small),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _openStoreMap,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Buka lokasi toko'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _openWhatsApp,
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('WhatsApp toko'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.image});

  final Map<String, dynamic> image;

  @override
  Widget build(BuildContext context) {
    final url = image['imageUrl']?.toString() ?? '';
    final caption = image['caption']?.toString() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
            ),
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: sans(11.5, color: BC.muted)),
        ],
      ],
    );
  }
}

class _EmptyDocumentation extends StatelessWidget {
  const _EmptyDocumentation();

  @override
  Widget build(BuildContext context) => const Row(
        children: [
          Expanded(child: _PhotoPlaceholder(label: 'Foto toko')),
          SizedBox(width: 10),
          Expanded(child: _PhotoPlaceholder(label: 'Pencapaian toko')),
        ],
      );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.label = 'Foto dokumentasi'});

  final String label;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF6EFE3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: BC.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.photo_outlined, size: 34, color: BC.gold),
              const SizedBox(height: 5),
              Text(label, style: sans(11, color: BC.muted)),
            ],
          ),
        ),
      );
}
