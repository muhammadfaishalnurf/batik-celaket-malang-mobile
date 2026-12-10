import 'package:flutter/foundation.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/cart/models/cart_item.dart';
import 'package:batik_celaket/features/orders/models/order.dart';
import 'package:batik_celaket/features/orders/repositories/orders_repository.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._repository);

  final OrdersRepository _repository;
  List<Order> get orders => _repository.orders;
  bool loading = false;
  String? error;

  int get total => orders.length;
  int get shippingCount =>
      orders.where((o) => o.status == OrderStatus.dikirim).length;

  Future<ApiResponse> createOrder({
    required List<CartItem> items,
    required String token,
    required String recipientName,
    required String phone,
    required String address,
    required String paymentMethod,
    required int addressId,
    String? voucherCode,
  }) async {
    final response = await _repository.createOrder(
      items: items,
      token: token,
      recipientName: recipientName,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      addressId: addressId,
      voucherCode: voucherCode,
    );
    if (response.ok) {
      final orderData = response.data?['order'];
      final paymentData = response.data?['payment'];
      final paymentUrl = paymentData is Map<String, dynamic>
          ? paymentData['redirectUrl']
          : null;
      if (orderData is! Map<String, dynamic> ||
          orderData['number'] is! String ||
          paymentData is! Map<String, dynamic> ||
          paymentUrl is! String ||
          Uri.tryParse(paymentUrl)?.scheme != 'https') {
        return const ApiResponse(
          ok: false,
          status: 502,
          message: 'Respons pembayaran dari server tidak valid.',
        );
      }
      final createdOrder = <String, dynamic>{
        ...orderData,
        'createdAt': DateTime.now().toIso8601String(),
        'items': items
            .map((item) => {
                  'product': {
                    'id': item.product.id,
                    'name': item.product.name,
                    'price': item.product.price,
                    'tag': item.product.tag,
                    'description': item.product.description,
                    'details': item.product.details,
                    'imageUrl': item.product.imageUrl,
                  },
                  'size': item.size,
                  'qty': item.qty,
                })
            .toList(),
        'paymentUrl': paymentUrl,
      };
      _repository.addRemoteOrder(Order.fromJson(createdOrder));
      notifyListeners();
    }
    return response;
  }

  Future<String?> load(String token) async {
    loading = true;
    error = null;
    notifyListeners();
    final response = await _repository.loadOrders(token);
    if (!response.ok) {
      error = response.message;
    } else {
      final rawItems = response.data?['items'];
      if (rawItems is! List) {
        error = 'Format daftar pesanan dari server tidak valid.';
      } else {
        _repository.replaceOrders(
          rawItems
              .whereType<Map<String, dynamic>>()
              .map(Order.fromJson)
              .toList(),
        );
      }
    }
    loading = false;
    notifyListeners();
    if (error != null) return error;
    return null;
  }

  Future<ApiResponse> cancelOrder(int id, String token) =>
      _repository.cancelOrder(id, token);

  Future<ApiResponse> confirmReceived(int id, String token) =>
      _repository.confirmReceived(id, token);

  void addOrder(List<CartItem> items, int total) {
    _repository.addOrder(items, total);
    notifyListeners();
  }
}
