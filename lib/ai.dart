import 'dart:convert';

import 'package:http/http.dart' as http;

/// One place for every call to the free keyless model.
///
/// It tells the truth about the free tier: one request every 45 seconds per IP.
/// Callers get a real answer or a real error, never a made-up one.
class Ai {
  static const endpoint = 'https://text.pollinations.ai/openai';

  static int retrySeconds(String body) {
    try {
      final j = jsonDecode(body) as Map<String, dynamic>;
      final msg = (j['error'] as Map?)?['message']?.toString() ?? '';
      final m = RegExp(r'after (\d+)s').firstMatch(msg);
      if (m != null) return int.parse(m.group(1)!);
    } catch (_) {}
    return 45;
  }

  static String clean(String text) => text
      .replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1')
      .replaceAll(RegExp(r'^\s*[*-]\s+', multiLine: true), '• ')
      .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
      .replaceAll('`', '')
      .trim();

  /// [onWait] gets the seconds left so the UI can show a real countdown.
  static Future<String> ask(
    List<Map<String, String>> messages, {
    void Function(int secondsLeft)? onWait,
    Duration timeout = const Duration(seconds: 120),
  }) async {
    final payload = jsonEncode({'model': 'openai', 'messages': messages});

    Future<http.Response> send() => http
        .post(Uri.parse(endpoint), headers: {'Content-Type': 'application/json'}, body: payload)
        .timeout(timeout);

    var res = await send();
    if (res.statusCode == 402 || res.statusCode == 429) {
      final wait = retrySeconds(res.body);
      for (var left = wait; left > 0; left--) {
        onWait?.call(left);
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      onWait?.call(0);
      res = await send();
    }
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final out = ((body['choices'] as List?)?.first as Map?)?['message']?['content']?.toString();
    if (out == null || out.trim().isEmpty) throw Exception('رد فاضي');
    return clean(out);
  }
}
