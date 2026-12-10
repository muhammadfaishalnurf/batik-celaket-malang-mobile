import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

class CartItem {
  final Product product;
  String size;
  int qty;
  bool selected;

  CartItem({required this.product, required this.size, this.qty = 1, this.selected = true});

  int get lineTotal => product.price * qty;
}
