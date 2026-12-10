import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/account/models/voucher.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

class AccountRepository {
  Future<List<SavedAddress>> loadAddresses(String token) async {
    final response =
        await ApiClient.request('GET', '/api/addresses', token: token);
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    if (items is! List) {
      throw Exception('Format daftar alamat dari server tidak valid.');
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(SavedAddress.fromJson)
        .toList();
  }

  Future<ApiResponse> saveAddress(
    SavedAddress address,
    String token, {
    int? id,
  }) =>
      ApiClient.request(
        id == null ? 'POST' : 'PUT',
        id == null ? '/api/addresses' : '/api/addresses/$id',
        token: token,
        body: address.toJson(),
      );

  Future<ApiResponse> deleteAddress(int id, String token) =>
      ApiClient.request('DELETE', '/api/addresses/$id', token: token);

  Future<List<Product>> loadFavorites(String token) async {
    final response =
        await ApiClient.request('GET', '/api/favorites', token: token);
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    if (items is! List) {
      throw Exception('Format daftar favorit dari server tidak valid.');
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Future<ApiResponse> addFavorite(String productId, String token) =>
      ApiClient.request(
        'POST',
        '/api/favorites',
        token: token,
        body: {'productId': int.tryParse(productId) ?? productId},
      );

  Future<ApiResponse> removeFavorite(String productId, String token) =>
      ApiClient.request(
        'DELETE',
        '/api/favorites/${Uri.encodeComponent(productId)}',
        token: token,
      );

  Future<List<Voucher>> loadVouchers(int subtotal, String token) async {
    final response = await ApiClient.request(
      'GET',
      '/api/vouchers/available?subtotal=$subtotal',
      token: token,
    );
    if (!response.ok) throw Exception(response.message);
    final items = response.data?['items'];
    if (items is! List) {
      throw Exception('Format daftar voucher dari server tidak valid.');
    }
    return items.whereType<Map<String, dynamic>>().map(Voucher.fromJson).toList();
  }

  Future<ApiResponse> validateVoucher(
    String code,
    int subtotal,
    String token,
  ) =>
      ApiClient.request(
        'POST',
        '/api/vouchers/validate',
        token: token,
        body: {'code': code, 'subtotal': subtotal},
      );
}
