import 'package:batik_celaket/core/config.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';
import 'package:batik_celaket/features/cart/models/cart_item.dart';
import 'package:batik_celaket/features/demo/repositories/demo_data.dart';

class CartRepository {
  final List<CartItem> items = [];

  CartRepository() {
    if (AppConfig.seedDemoData) {
      items.addAll([
        CartItem(product: productById('p1'), size: 'L'),
        CartItem(product: productById('p2'), size: 'M'),
      ]);
    }
  }

  void add(Product product, String size) {
    final existing = items.where((item) => item.product.id == product.id && item.size == size);
    if (existing.isNotEmpty) {
      existing.first.qty += 1;
    } else {
      items.add(CartItem(product: product, size: size));
    }
  }

  void toggle(CartItem item) => item.selected = !item.selected;

  void setAll(bool value) {
    for (final item in items) {
      item.selected = value;
    }
  }

  void changeQty(CartItem item, int delta) {
    final next = item.qty + delta;
    if (next >= 1) item.qty = next;
  }

  void remove(CartItem item) => items.remove(item);

  void removeAll(List<CartItem> selected) {
    items.removeWhere(selected.contains);
  }
}
