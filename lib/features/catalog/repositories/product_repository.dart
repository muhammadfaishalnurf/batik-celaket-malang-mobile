import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';
import 'package:batik_celaket/features/catalog/models/product_page.dart';

class ProductRepository {
  Future<ProductPage> getProducts({
    String? tag,
    String? category,
    String? query,
    int page = 1,
    int limit = 50,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (tag != null && tag.isNotEmpty) 'tag': tag,
      if (category != null && category.isNotEmpty) 'category': category,
      if (query != null && query.isNotEmpty) 'q': query,
    };
    final response = await ApiClient.request(
      'GET',
      '/api/products?${Uri(queryParameters: params).query}',
    );
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    final pagination = response.data?['pagination'];
    if (items is! List) throw Exception('Format daftar produk dari server tidak valid.');
    return ProductPage(
      items: items.whereType<Map<String, dynamic>>().map(Product.fromJson).toList(),
      pagination: pagination is Map<String, dynamic> ? pagination : const {},
    );
  }

  Future<List<Category>> getCategories() async {
    final response = await ApiClient.request('GET', '/api/categories');
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    if (items is! List) throw Exception('Format daftar kategori dari server tidak valid.');
    return items.whereType<Map<String, dynamic>>().map(Category.fromJson).toList();
  }

  Future<Product> getProduct(String id) async {
    final response = await ApiClient.request('GET', '/api/products/${Uri.encodeComponent(id)}');
    if (!response.ok) throw Exception(response.message);
    final product = response.data?['product'];
    if (product is! Map<String, dynamic>) throw Exception('Data produk tidak ditemukan.');
    return Product.fromJson(product);
  }
}
