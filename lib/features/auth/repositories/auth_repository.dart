import 'package:shared_preferences/shared_preferences.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/auth/models/auth_user.dart';

class AuthSession {
  final String token;
  final AuthUser user;

  const AuthSession({required this.token, required this.user});
}

class AuthRepository {
  static const _tokenKey = 'bc_token';

  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) return null;

    final response =
        await ApiClient.request('GET', '/api/auth/me', token: token);
    if (response.ok && response.data?['user'] is Map<String, dynamic>) {
      return AuthSession(
        token: token,
        user: AuthUser.fromJson(response.data!['user'] as Map<String, dynamic>),
      );
    }
    if (response.status == 401 || response.status == 403) {
      await prefs.remove(_tokenKey);
    }
    return null;
  }

  Future<ApiResponse> login(String email, String password) async {
    final response = await ApiClient.request(
      'POST',
      '/api/auth/login',
      body: {'username': email.trim(), 'password': password},
    );
    if (response.ok && response.data != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, response.data!['token'] as String);
    }
    return response;
  }

  Future<ApiResponse> updateProfile({
    required String token,
    required String name,
    required String email,
    required String phone,
  }) =>
      ApiClient.request(
        'PATCH',
        '/api/auth/profile',
        token: token,
        body: {
          'namaLengkap': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
        },
      );

  Future<ApiResponse> register(String name, String email, String password) {
    return ApiClient.request('POST', '/api/auth/register', body: {
      'namaLengkap': name.trim(),
      'email': email.trim(),
      'password': password,
      'accountType': 'PELANGGAN',
    });
  }

  Future<void> logout(String? token) async {
    if (token != null) {
      await ApiClient.request('POST', '/api/auth/logout', token: token);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
