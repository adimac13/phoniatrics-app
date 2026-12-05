import 'dart:convert';

import 'package:http/http.dart' as http;

class ChatClient {
  final String baseURL;

  ChatClient({required this.baseURL});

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
