import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../brand.dart';

/// Documents: paste text, get a real summary from the model.
///
/// No upload, no account: the text goes to the same keyless endpoint the chat
/// uses, and the screen says so. It does not claim to read PDFs it cannot read.
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});
  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  static const _endpoint = 'https://text.pollinations.ai/openai';

  final _controller = TextEditingController();
  bool _busy = false;
  String? _result;
  String? _error;
  String? _note;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _retrySeconds(String body) {
    try {
      final j = jsonDecode(body) as Map<String, dynamic>;
      final msg = (j['error'] as Map?)?['message']?.toString() ?? '';
      final m = RegExp(r'after (\d+)s').firstMatch(msg);
      if (m != null) return int.parse(m.group(1)!);
    } catch (_) {}
    return 45;
  }

  Future<void> _summarise() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _note = 'بنقرأ النص…';
    });

    final payload = jsonEncode({
      'model': 'openai',
      'messages': [
        {
          'role': 'system',
          'content': 'You summarise documents. Answer in the language of the document. '
              'Give: 5 short bullet points of the key facts, then one line of what the document is for. '
              'Only use what is in the text. If something is missing, say it is not in the document.',
        },
        {'role': 'user', 'content': text.length > 12000 ? text.substring(0, 12000) : text},
      ],
    });

    try {
      var res = await http
          .post(Uri.parse(_endpoint), headers: {'Content-Type': 'application/json'}, body: payload)
          .timeout(const Duration(seconds: 90));

      if (res.statusCode == 402 || res.statusCode == 429) {
        final wait = _retrySeconds(res.body);
        for (var left = wait; left > 0; left--) {
          if (!mounted) return;
          setState(() => _note = 'الحد المجاني: طلب واحد كل ٤٥ ثانية. هستنى $left ث…');
          await Future<void>.delayed(const Duration(seconds: 1));
        }
        if (!mounted) return;
        setState(() => _note = 'بنلخص…');
        res = await http
            .post(Uri.parse(_endpoint), headers: {'Content-Type': 'application/json'}, body: payload)
            .timeout(const Duration(seconds: 90));
      }

      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final out = ((body['choices'] as List?)?.first as Map?)?['message']?['content']?.toString().trim();
      if (out == null || out.isEmpty) throw Exception('رد فاضي');

      setState(() {
        _result = out
            .replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1')
            .replaceAll(RegExp(r'^\s*[*-]\s+', multiLine: true), '• ')
            .replaceAll('`', '')
            .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
            .trim();
        _note = null;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = 'مش قادر ألخص دلوقتي: $e';
        _note = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Brand.chromeSilver.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('النص', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
              TextField(
                controller: _controller,
                maxLines: 8,
                minLines: 4,
                style: const TextStyle(fontSize: 13.5, height: 1.7),
                decoration: InputDecoration(
                  hintText: 'الصق نص المستند هنا…',
                  hintStyle: TextStyle(fontSize: 13, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'قراءة ملفات PDF من الجهاز لسه مش مبنية. النص المنسوخ هو اللي بيشتغل دلوقتي.',
                      style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: _busy ? null : _summarise,
            style: FilledButton.styleFrom(
              backgroundColor: Brand.electricBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                : const Text('لخّص المستند', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_note!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Brand.chromeSilver.withValues(alpha: 0.65))),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFFFF8A8A))),
          ),
        if (_result != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Brand.chromeSilver.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
            ),
            child: SelectableText(
              _result!,
              style: const TextStyle(fontSize: 13, height: 1.8),
            ),
          ),
        ],
      ],
    );
  }
}
