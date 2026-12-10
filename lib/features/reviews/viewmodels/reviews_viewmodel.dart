import 'package:flutter/foundation.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/reviews/models/product_review.dart';
import 'package:batik_celaket/features/reviews/repositories/reviews_repository.dart';

class ReviewsViewModel extends ChangeNotifier {
  ReviewsViewModel(this._repository);

  final ReviewsRepository _repository;
  List<ProductReview> reviews = [];
  bool loading = false;
  String? error;

  Future<String?> load(String productId, String token) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      reviews = await _repository.load(productId, token);
      return null;
    } catch (exception) {
      error = exception.toString().replaceFirst('Exception: ', '');
      return error;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> submit({
    required int orderItemId,
    required int rating,
    required String comment,
    required String token,
  }) =>
      _repository.create(
        orderItemId: orderItemId,
        rating: rating,
        comment: comment,
        token: token,
      );
}
