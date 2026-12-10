import 'package:flutter/foundation.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/auth/models/auth_user.dart';
import 'package:batik_celaket/features/auth/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;
  AuthUser? user;
  String? _token;
  bool ready = false;

  bool get isLoggedIn => user != null;
  String? get token => _token;

  /// Dipanggil sekali saat aplikasi dibuka: pulihkan sesi dari token tersimpan.
  Future<void> init() async {
    final session = await _repository.restoreSession();
    _token = session?.token;
    user = session?.user;
    ready = true;
    notifyListeners();
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> login(String email, String password) async {
    final res = await _repository.login(email, password);
    if (!res.ok || res.data == null) return res.message;
    _token = res.data!['token'] as String;
    user = AuthUser.fromJson(res.data!['user'] as Map<String, dynamic>);
    notifyListeners();
    return null;
  }

  /// Mendaftar sebagai PELANGGAN lalu langsung login. Null jika sukses.
  Future<String?> register(String nama, String email, String password) async {
    final response = await _repository.register(nama, email, password);
    if (!response.ok) return response.firstError;
    return login(email, password);
  }

  Future<ApiResponse> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final token = _token;
    if (token == null) {
      return const ApiResponse(
        ok: false,
        status: 401,
        message: 'Silakan masuk kembali untuk mengubah profil.',
      );
    }
    final response = await _repository.updateProfile(
      token: token,
      name: name,
      email: email,
      phone: phone,
    );
    final rawUser = response.data?['user'];
    if (response.ok && rawUser is Map<String, dynamic>) {
      user = AuthUser.fromJson(rawUser);
      notifyListeners();
      return response;
    }
    if (response.ok) {
      return const ApiResponse(
        ok: false,
        status: 502,
        message:
            'Profil berhasil dikirim, tetapi respons user dari server tidak valid.',
      );
    }
    return response;
  }

  Future<void> logout() async {
    await _repository.logout(_token);
    _token = null;
    user = null;
    notifyListeners();
  }
}
