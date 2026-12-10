import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';

class ApiResponse {
  final bool ok;
  final int status;
  final String message;
  final Map<String, dynamic>? data;
  final Map<String, dynamic>? errors;

  const ApiResponse({
    required this.ok,
    required this.status,
    required this.message,
    this.data,
    this.errors,
  });

  /// Pesan error pertama dari field validasi (jika ada), jika tidak pakai [message].
  String get firstError {
    if (errors != null && errors!.isNotEmpty) {
      return errors!.values.first.toString();
    }
    return message;
  }
}

/// Pembungkus HTTP ke backend Express. Tidak pernah melempar error.
class ApiClient {
  static Future<ApiResponse> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Duration timeout = const Duration(seconds: 12),
  }) async {
    try {
      final uri = Uri.parse('${AppConfig.apiUrl}$path');
      final headers = <String, String>{
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      late http.Response res;
      switch (method) {
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(timeout);
          break;
        case 'PUT':
          res = await http
              .put(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(timeout);
          break;
        case 'PATCH':
          res = await http
              .patch(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(timeout);
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(timeout);
          break;
        default:
          res = await http.get(uri, headers: headers).timeout(timeout);
      }

      Map<String, dynamic> json = {};
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}

      final ok = res.statusCode >= 200 &&
          res.statusCode < 300 &&
          json['success'] != false;
      return ApiResponse(
        ok: ok,
        status: res.statusCode,
        message: (json['message'] as String?) ??
            (ok ? 'Berhasil.' : 'Terjadi kesalahan.'),
        data: json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : null,
        errors: json['errors'] is Map<String, dynamic>
            ? json['errors'] as Map<String, dynamic>
            : null,
      );
    } on TimeoutException {
      return const ApiResponse(
          ok: false, status: 0, message: 'Server tidak merespons. Coba lagi.');
    } catch (_) {
      return const ApiResponse(
        ok: false,
        status: 0,
        message:
            'Tidak dapat terhubung ke server. Pastikan backend sudah berjalan.',
      );
    }
  }
}
