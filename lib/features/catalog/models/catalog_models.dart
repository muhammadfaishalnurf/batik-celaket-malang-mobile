import 'package:flutter/material.dart';
import 'package:batik_celaket/core/config.dart';

enum Motif { sekarJagad, megaMendung, parang, kawung, truntum }

class Category {
  final String name;
  final String asset;
  final Motif motif;
  final int? id;
  final String? slug;
  final String? imageUrl;

  const Category(this.name, this.asset, this.motif, {this.id, this.slug, this.imageUrl});

  factory Category.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    return Category(
      name,
      '',
      motifFor(name),
      id: int.tryParse(json['id']?.toString() ?? ''),
      slug: json['slug']?.toString(),
      imageUrl: resolveImageUrl(json['imageUrl']?.toString()),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String tag;
  final int price;
  final String image;
  final Color tone;
  final Motif motif;
  final String description;
  final List<String> details;
  final String? slug;
  final String status;
  final Category? category;
  final List<ProductImageData> images;
  final List<ProductVariant> variants;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.tag,
    required this.price,
    required this.image,
    required this.tone,
    required this.motif,
    required this.description,
    required this.details,
    this.slug,
    this.status = 'ACTIVE',
    this.category,
    this.images = const [],
    this.variants = const [],
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'];
    final imageJson = json['images'];
    final variantJson = json['variants'];
    final imageList = imageJson is List ? imageJson : const [];
    final variantList = variantJson is List ? variantJson : const [];
    final name = json['name']?.toString() ?? '';
    final resolvedImages = imageList
        .whereType<Map<String, dynamic>>()
        .map(ProductImageData.fromJson)
        .toList();
    final imageUrl = resolveImageUrl(
      json['imageUrl']?.toString() ??
          (resolvedImages.isNotEmpty ? resolvedImages.first.url : null),
    );

    return Product(
      id: json['id']?.toString() ?? '',
      name: name,
      tag: json['tag']?.toString() ?? '',
      price: _toInt(json['price']),
      image: '',
      tone: toneFor(motifFor(name)),
      motif: motifFor('${categoryJson is Map ? categoryJson['name'] : ''} $name'),
      description: json['description']?.toString() ?? '',
      details: json['details'] is List
          ? (json['details'] as List).map((value) => value.toString()).toList()
          : const [],
      slug: json['slug']?.toString(),
      status: json['status']?.toString() ?? '',
      category: categoryJson is Map<String, dynamic> ? Category.fromJson(categoryJson) : null,
      images: resolvedImages,
      variants: variantList
          .whereType<Map<String, dynamic>>()
          .map(ProductVariant.fromJson)
          .toList(),
      imageUrl: imageUrl,
    );
  }
}

class ProductImageData {
  final int? id;
  final String url;
  final int position;

  const ProductImageData({this.id, required this.url, this.position = 0});

  factory ProductImageData.fromJson(Map<String, dynamic> json) => ProductImageData(
        id: _toInt(json['id']),
        url: resolveImageUrl(json['url']?.toString()) ?? '',
        position: _toInt(json['position']),
      );
}

class ProductVariant {
  final int? id;
  final String size;
  final int stock;

  const ProductVariant({this.id, required this.size, this.stock = 0});

  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        id: _toInt(json['id']),
        size: json['size']?.toString() ?? '',
        stock: _toInt(json['stock']),
      );
}

int _toInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

String? resolveImageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  final uri = Uri.tryParse(path);
  if (uri != null && uri.hasScheme) return path;
  return Uri.parse(AppConfig.apiUrl).resolve(path).toString();
}

Motif motifFor(String value) {
  final text = value.toLowerCase();
  if (text.contains('mega') || text.contains('mendung')) return Motif.megaMendung;
  if (text.contains('parang')) return Motif.parang;
  if (text.contains('kawung')) return Motif.kawung;
  if (text.contains('truntum')) return Motif.truntum;
  return Motif.sekarJagad;
}

Color toneFor(Motif motif) {
  switch (motif) {
    case Motif.sekarJagad:
      return const Color(0xFF9C7A55);
    case Motif.megaMendung:
      return const Color(0xFFB5651D);
    case Motif.parang:
      return const Color(0xFF6B4423);
    case Motif.kawung:
      return const Color(0xFFD9A85F);
    case Motif.truntum:
      return const Color(0xFF5A3A1E);
  }
}
