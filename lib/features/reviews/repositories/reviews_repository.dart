import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/reviews/models/product_review.dart';

class ReviewsRepository {
  Future<List<ProductReview>> load(String productId, String token) async {
    final response = await ApiClient.request(
      'GET',
      '/api/products/${Uri.encodeComponent(productId)}/reviews',
      token: token,
    );
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    if (items is! List) {
      throw Exception('Format ulasan produk dari server tidak valid.');
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(ProductReview.fromJson)
        .toList();
  }

  Future<ApiResponse> create({
    required int orderItemId,
    required int rating,
    required String comment,
    required String token,
  }) =>
      ApiClient.request(
        'POST',
        '/api/reviews',
        token: token,
        body: {
          'orderItemId': orderItemId,
          'rating': rating,
          'comment': comment,
        },
      );
}
