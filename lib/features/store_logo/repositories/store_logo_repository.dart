import 'package:batik_celaket/core/api_client.dart';

class StoreLogoRepository {
  Future<String?> getLogoUrl() async {
    final response = await ApiClient.request('GET', '/api/store/logo');
    if (!response.ok) throw Exception(response.message);

    final logoUrl = response.data?['logoUrl'];
    if (logoUrl == null) return null;
    if (logoUrl is! String || logoUrl.trim().isEmpty) {
      throw Exception('Alamat logo toko dari server tidak valid.');
    }
    return logoUrl;
  }
}
