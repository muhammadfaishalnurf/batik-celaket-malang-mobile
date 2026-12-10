import 'package:flutter_test/flutter_test.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/orders/models/order.dart';
import 'package:batik_celaket/features/reviews/models/product_review.dart';

void main() {
  test('saved address reads and writes backend fields', () {
    final address = SavedAddress.fromJson({
      'id': 12,
      'label': 'Rumah',
      'recipientName': 'Dewi',
      'phone': '08123456789',
      'province': 'Jawa Timur',
      'city': 'Malang',
      'postalCode': '65112',
      'address': 'Jl. Celaket',
      'isDefault': true,
    });

    expect(address.id, 12);
    expect(address.fullAddress, 'Jl. Celaket, Malang, Jawa Timur 65112');
    expect(address.toJson()['isDefault'], isTrue);
    expect(address.toJson()['recipientName'], 'Dewi');
  });

  test('order reads review eligibility and shipment tracking', () {
    final order = Order.fromJson({
      'id': 5,
      'number': 'BC-0005',
      'status': 'COMPLETED',
      'total': 250000,
      'items': [
        {
          'orderItemId': 41,
          'reviewed': false,
          'size': 'L',
          'qty': 1,
          'product': {'id': 9, 'name': 'Batik', 'price': 250000},
        },
      ],
      'shipment': {
        'carrier': 'JNE',
        'trackingNumber': 'RESI123',
        'shippedAt': '2026-11-17T10:00:00.000Z',
      },
    });

    expect(order.status, OrderStatus.selesai);
    expect(order.lines.single.orderItemId, 41);
    expect(order.lines.single.reviewed, isFalse);
    expect(order.shipment?.carrier, 'JNE');
    expect(order.shipment?.trackingNumber, 'RESI123');
  });

  test('review rating is constrained to displayable stars', () {
    final review = ProductReview.fromJson({
      'rating': 9,
      'comment': 'Bagus',
      'customerName': 'Dewi',
    });

    expect(review.rating, 5);
  });
}
