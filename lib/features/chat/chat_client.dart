import 'dart:convert';

import 'package:http/http.dart' as http;

class ChatClient {
  final String baseURL;
  final String? fallbackURL;

  ChatClient({required this.baseURL, this.fallbackURL});

  bool _isValidUrl(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<({bool ok, bool shouldFallback, String message})> _sendRequest(
    String targetBaseURL,
    String prompt,
  ) async {
    try {
      final cleanBase = targetBaseURL.trim().replaceAll(RegExp(r'/+$'), '');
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
        return (
          ok: true,
          shouldFallback: false,
          message: (data['response'] ?? 'Error: Empty response').toString(),
        );
      }
      return (
        ok: false,
        shouldFallback: response.statusCode >= 500,
        message: "Server error: ${response.statusCode}",
      );
    } catch (e) {
      return (ok: false, shouldFallback: true, message: "Error: $e");
    }
  }

  Future<String> ask(String prompt) async {
    final primary = await _sendRequest(baseURL, prompt);
    if (primary.ok) return primary.message;

    if (primary.shouldFallback && _isValidUrl(fallbackURL)) {
      final fallback = await _sendRequest(fallbackURL!, prompt);
      return fallback.message;
    }

    return primary.message;
  }
}
