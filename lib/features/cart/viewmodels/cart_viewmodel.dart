import 'package:flutter/foundation.dart';
import 'package:batik_celaket/core/config.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';
import 'package:batik_celaket/features/cart/models/cart_item.dart';
import 'package:batik_celaket/features/cart/repositories/cart_repository.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel(this._repository);

  final CartRepository _repository;

  List<CartItem> get items => _repository.items;

  List<CartItem> get selectedItems => items.where((i) => i.selected).toList();
  int get selectedCount => selectedItems.fold(0, (sum, i) => sum + i.qty);
  int get subtotal => selectedItems.fold(0, (sum, i) => sum + i.lineTotal);
  int get shipping => selectedItems.isEmpty ? 0 : AppConfig.shippingCost;
  int get total => subtotal + shipping;
  bool get allSelected => items.isNotEmpty && items.every((i) => i.selected);
  int get badgeCount => items.fold(0, (sum, i) => sum + i.qty);

  void add(Product product, String size) {
    _repository.add(product, size);
    notifyListeners();
  }

  void toggle(CartItem item) {
    _repository.toggle(item);
    notifyListeners();
  }

  void setAll(bool value) {
    _repository.setAll(value);
    notifyListeners();
  }

  void changeQty(CartItem item, int delta) {
    _repository.changeQty(item, delta);
    notifyListeners();
  }

  void remove(CartItem item) {
    _repository.remove(item);
    notifyListeners();
  }

  void removeAll(List<CartItem> list) {
    _repository.removeAll(list);
    notifyListeners();
  }
}
