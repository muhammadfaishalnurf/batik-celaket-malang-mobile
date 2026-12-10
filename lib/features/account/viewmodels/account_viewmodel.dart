import 'package:flutter/foundation.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/account/models/voucher.dart';
import 'package:batik_celaket/features/account/repositories/account_repository.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

class AccountViewModel extends ChangeNotifier {
  AccountViewModel(this._repository);

  final AccountRepository _repository;
  List<SavedAddress> addresses = [];
  List<Product> favorites = [];
  List<Voucher> vouchers = [];
  bool addressesLoading = false;
  bool favoritesLoading = false;
  bool vouchersLoading = false;
  String? addressesError;
  String? favoritesError;
  String? vouchersError;

  Future<String?> loadAddresses(String token) async {
    addressesLoading = true;
    addressesError = null;
    notifyListeners();
    try {
      addresses = await _repository.loadAddresses(token);
      return null;
    } catch (error) {
      addressesError = _message(error);
      return addressesError;
    } finally {
      addressesLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> saveAddress(
    SavedAddress address,
    String token, {
    int? id,
  }) async {
    final response = await _repository.saveAddress(address, token, id: id);
    if (response.ok) {
      final rawAddress = response.data?['address'];
      if (rawAddress is! Map<String, dynamic>) {
        return const ApiResponse(
          ok: false,
          status: 502,
          message:
              'Alamat tersimpan, tetapi respons alamat dari server tidak valid.',
        );
      }
      final saved = SavedAddress.fromJson(rawAddress);
      addresses = [
        for (final existing in addresses)
          if (existing.id != saved.id)
            saved.isDefault && existing.isDefault
                ? existing.copyWith(isDefault: false)
                : existing,
        saved,
      ]..sort((a, b) {
          if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
          return (b.id ?? 0).compareTo(a.id ?? 0);
        });
      addressesError = null;
      notifyListeners();
    }
    return response;
  }

  Future<ApiResponse> deleteAddress(int id, String token) async {
    final response = await _repository.deleteAddress(id, token);
    if (response.ok) await loadAddresses(token);
    return response;
  }

  Future<String?> loadFavorites(String token) async {
    favoritesLoading = true;
    favoritesError = null;
    notifyListeners();
    try {
      favorites = await _repository.loadFavorites(token);
      return null;
    } catch (error) {
      favoritesError = _message(error);
      return favoritesError;
    } finally {
      favoritesLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> addFavorite(Product product, String token) async {
    final response = await _repository.addFavorite(product.id, token);
    if (response.ok) await loadFavorites(token);
    return response;
  }

  Future<ApiResponse> removeFavorite(String productId, String token) async {
    final response = await _repository.removeFavorite(productId, token);
    if (response.ok) await loadFavorites(token);
    return response;
  }

  Future<String?> loadVouchers(int subtotal, String token) async {
    vouchersLoading = true;
    vouchersError = null;
    notifyListeners();
    try {
      vouchers = await _repository.loadVouchers(subtotal, token);
      return null;
    } catch (error) {
      vouchersError = _message(error);
      return vouchersError;
    } finally {
      vouchersLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> validateVoucher(
    String code,
    int subtotal,
    String token,
  ) =>
      _repository.validateVoucher(code, subtotal, token);

  static String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
