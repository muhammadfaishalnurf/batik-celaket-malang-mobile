import 'package:flutter/material.dart';
import 'package:batik_celaket/features/shared/models/models.dart';

const categories = <Category>[
  Category('Sekar Jagad', 'assets/images/motif_sekar_jagad.jpg', Motif.sekarJagad),
  Category('Mega Mendung', 'assets/images/motif_mega_mendung.jpg', Motif.megaMendung),
  Category('Parang', 'assets/images/motif_parang.jpg', Motif.parang),
  Category('Kawung', 'assets/images/motif_kawung.jpg', Motif.kawung),
  Category('Truntum', 'assets/images/motif_truntum.jpg', Motif.truntum),
];

const productTags = <String>['TULIS', 'MODERN', 'SILK', 'CAP'];

const products = <Product>[
  Product(
    id: 'p1',
    name: 'Kemeja Batik Tulis Sekar Jagad Malang',
    tag: 'TULIS',
    price: 680000,
    image: 'assets/images/kemeja_tulis.jpg',
    tone: Color(0xFF9C7A55),
    motif: Motif.sekarJagad,
    description:
        'Tampil elegan dengan kemeja batik tulis khas Malang dengan motif Sekar Jagad. '
        'Dibuat dengan sentuhan tradisional yang cocok digunakan untuk acara formal maupun '
        'nonformal, serta nyaman digunakan untuk aktivitas sehari-hari.',
    details: [
      'Batik tulis khas Malang',
      'Motif Sekar Jagad',
      'Desain klasik dan elegan',
      'Cocok untuk acara formal maupun nonformal',
    ],
  ),
  Product(
    id: 'p2',
    name: 'Blouse Batik Modern Mega Mendung Gold',
    tag: 'MODERN',
    price: 450000,
    image: 'assets/images/blouse_modern.jpg',
    tone: Color(0xFFE9E4DC),
    motif: Motif.megaMendung,
    description:
        'Blouse batik modern dengan motif Mega Mendung berpadu aksen emas. Potongan feminin '
        'dengan lengan lebar yang nyaman untuk acara santai maupun semi formal.',
    details: [
      'Motif Mega Mendung Gold',
      'Potongan modern',
      'Bahan adem dan nyaman',
      'Cocok untuk acara semi formal',
    ],
  ),
  Product(
    id: 'p3',
    name: 'Outer Silk Kebaya Motif Parang Kusumo',
    tag: 'SILK',
    price: 520000,
    image: 'assets/images/outer_silk.jpg',
    tone: Color(0xFFBFA987),
    motif: Motif.parang,
    description:
        'Outer berbahan silk dengan motif Parang Kusumo yang jatuh dan ringan. Mudah '
        'dipadukan dengan berbagai busana untuk tampilan kebaya modern.',
    details: [
      'Bahan silk premium',
      'Motif Parang Kusumo',
      'Jatuh dan ringan',
      'Mudah dipadukan',
    ],
  ),
  Product(
    id: 'p4',
    name: 'Kemeja Casual Slimfit Kawung Gula Aren',
    tag: 'CAP',
    price: 380000,
    image: 'assets/images/kemeja_casual.jpg',
    tone: Color(0xFFD9A85F),
    motif: Motif.kawung,
    description:
        'Kemeja casual slimfit dengan motif Kawung warna gula aren. Batik cap berkualitas '
        'dengan potongan pas badan untuk tampilan rapi sehari-hari.',
    details: [
      'Batik cap',
      'Motif Kawung Gula Aren',
      'Potongan slimfit',
      'Nyaman untuk aktivitas harian',
    ],
  ),
];

const sizes = <String>['S', 'M', 'L', 'XL', 'XXL'];

Product productById(String id) => products.firstWhere((p) => p.id == id);

List<Order> seedOrders() => [
      Order(
        number: 'BC-240318-001',
        dateText: '18 Mar 2026 • 14:20 WIB',
        status: OrderStatus.dikirim,
        lines: [OrderLine(productById('p1'), 'L', 1)],
        total: 680000,
      ),
      Order(
        number: 'BC-240318-002',
        dateText: '18 Mar 2026 • 15:05 WIB',
        status: OrderStatus.menungguPembayaran,
        lines: [OrderLine(productById('p2'), 'M', 1)],
        total: 450000,
      ),
      Order(
        number: 'BC-240317-003',
        dateText: '17 Mar 2026 • 09:30 WIB',
        status: OrderStatus.selesai,
        lines: [OrderLine(productById('p3'), 'XL', 1)],
        total: 520000,
      ),
    ];
