import 'package:batik_celaket/core/config.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/cart/models/cart_item.dart';
import 'package:batik_celaket/features/demo/repositories/demo_data.dart';
import 'package:batik_celaket/features/orders/models/order.dart';

class OrdersRepository {
  final List<Order> orders = [];

  OrdersRepository() {
    if (AppConfig.seedDemoData) orders.addAll(seedOrders());
  }

  void addOrder(List<CartItem> items, int total) {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    orders.insert(
      0,
      Order(
        number:
            'BC-${two(now.year % 100)}${two(now.month)}${two(now.day)}-${(orders.length + 1).toString().padLeft(3, '0')}',
        dateText:
            '${now.day} ${months[now.month - 1]} ${now.year} • ${two(now.hour)}:${two(now.minute)} WIB',
        status: OrderStatus.menungguPembayaran,
        lines: items
            .map((item) => OrderLine(item.product, item.size, item.qty))
            .toList(),
        total: total,
      ),
    );
  }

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
    final requestItems = <Map<String, dynamic>>[];
    for (final item in items) {
      final productId = int.tryParse(item.product.id);
      if (productId == null) {
        return ApiResponse(
          ok: false,
          status: 400,
          message:
              'ID produk ${item.product.id} tidak valid. Muat ulang katalog sebelum memesan.',
        );
      }
      requestItems.add({
        'productId': productId,
        'size': item.size,
        'quantity': item.qty,
      });
    }

    return ApiClient.request(
      'POST',
      '/api/orders',
      token: token,
      body: {
        'recipientName': recipientName,
        'phone': phone,
        'address': address,
        'addressId': addressId,
        if (voucherCode != null && voucherCode.isNotEmpty)
          'voucherCode': voucherCode,
        'paymentMethod': paymentMethod,
        'items': requestItems,
      },
    );
  }

  Future<ApiResponse> loadOrders(String token) =>
      ApiClient.request('GET', '/api/orders', token: token);

  Future<ApiResponse> cancelOrder(int id, String token) =>
      ApiClient.request('POST', '/api/orders/$id/cancel', token: token);

  Future<ApiResponse> confirmReceived(int id, String token) =>
      ApiClient.request('POST', '/api/orders/$id/confirm-received',
          token: token);

  void addRemoteOrder(Order order) {
    orders.removeWhere((existing) => existing.number == order.number);
    orders.insert(0, order);
  }

  void replaceOrders(List<Order> updated) {
    orders
      ..clear()
      ..addAll(updated);
  }
}
