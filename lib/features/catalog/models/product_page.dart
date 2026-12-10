import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

class ProductPage {
  final List<Product> items;
  final Map<String, dynamic> pagination;

  const ProductPage({required this.items, this.pagination = const {}});
}
