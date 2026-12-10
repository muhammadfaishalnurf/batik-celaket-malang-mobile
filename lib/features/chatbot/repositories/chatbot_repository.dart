import 'package:batik_celaket/core/api_client.dart';

class ChatbotRepository {
  Future<String> sendMessage({
    required String token,
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final response = await ApiClient.request(
      'POST',
      '/api/chatbot',
      token: token,
      timeout: const Duration(seconds: 55),
      body: {'message': message, 'history': history},
    );
    if (!response.ok) throw Exception(response.message);

    final reply = response.data?['reply'];
    if (reply is! String || reply.trim().isEmpty) {
      throw Exception('Respons chatbot tidak valid. Silakan coba lagi.');
    }
    return reply;
  }
}
