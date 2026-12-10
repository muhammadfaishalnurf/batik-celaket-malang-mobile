import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

enum OrderStatus { menungguPembayaran, diproses, dikirim, selesai, dibatalkan }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.menungguPembayaran:
        return 'Menunggu Pembayaran';
      case OrderStatus.diproses:
        return 'Sedang Diproses';
      case OrderStatus.dikirim:
        return 'Sedang Dikirim';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }
}

class OrderLine {
  final Product product;
  final String size;
  final int qty;
  final int? orderItemId;
  final bool reviewed;

  const OrderLine(
    this.product,
    this.size,
    this.qty, {
    this.orderItemId,
    this.reviewed = false,
  });
}

class Shipment {
  final String carrier;
  final String trackingNumber;
  final DateTime? shippedAt;

  const Shipment({
    required this.carrier,
    required this.trackingNumber,
    this.shippedAt,
  });

  factory Shipment.fromJson(Map<String, dynamic> json) => Shipment(
        carrier: json['carrier']?.toString() ?? '',
        trackingNumber: json['trackingNumber']?.toString() ?? '',
        shippedAt: DateTime.tryParse(json['shippedAt']?.toString() ?? ''),
      );
}

class Order {
  final int? id;
  final String number;
  final String dateText;
  final OrderStatus status;
  final List<OrderLine> lines;
  final int total;
  final String? paymentUrl;
  final Shipment? shipment;

  const Order({
    this.id,
    required this.number,
    required this.dateText,
    required this.status,
    required this.lines,
    required this.total,
    this.paymentUrl,
    this.shipment,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final lines = rawItems is List
        ? rawItems.whereType<Map<String, dynamic>>().map((item) {
            final productJson = item['product'];
            final product = productJson is Map<String, dynamic>
                ? Product.fromJson(productJson)
                : Product.fromJson(const <String, dynamic>{});
            return OrderLine(
              product,
              item['size']?.toString() ?? '',
              _toInt(item['qty']),
              orderItemId: _toInt(item['orderItemId']) > 0
                  ? _toInt(item['orderItemId'])
                  : null,
              reviewed: item['reviewed'] == true,
            );
          }).toList()
        : <OrderLine>[];
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    final rawStatus = json['status']?.toString();

    return Order(
      id: _toInt(json['id']) > 0 ? _toInt(json['id']) : null,
      number: json['number']?.toString() ?? '',
      dateText:
          createdAt == null ? 'Baru saja' : _formatDate(createdAt.toLocal()),
      status: switch (rawStatus) {
        'PROCESSING' => OrderStatus.diproses,
        'SHIPPED' => OrderStatus.dikirim,
        'COMPLETED' => OrderStatus.selesai,
        'CANCELLED' => OrderStatus.dibatalkan,
        _ => OrderStatus.menungguPembayaran,
      },
      lines: lines,
      total: _toInt(json['total']),
      paymentUrl: json['paymentUrl']?.toString(),
      shipment: json['shipment'] is Map<String, dynamic>
          ? Shipment.fromJson(json['shipment'] as Map<String, dynamic>)
          : null,
    );
  }
}

String _formatDate(DateTime date) {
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
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year} • ${two(date.hour)}:${two(date.minute)} WIB';
}

int _toInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
