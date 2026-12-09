/// HTTP client for sending chat prompts to the backend worker.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

/// Sends user prompts to the `/chat` endpoint at [baseURL].
class ChatClient {
  final String baseURL;

  /// Creates a [ChatClient] targeting [baseURL].
  ChatClient({required this.baseURL});

  /// Sends [prompt] as JSON to `/chat` and returns the reply text or an
  /// error string on timeout, non-200 status or request failure.
  Future<String> ask(String prompt) async {
    try {
      final cleanBase = baseURL.trim().replaceAll(RegExp(r'/+$'), '');
      final url = Uri.parse("$cleanBase/chat");
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'prompt': prompt}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['response'] ?? 'Error: Empty response').toString();
      }
      return "Server error: ${response.statusCode}";
    } catch (e) {
      return "Error: $e";
    }
  }
}
