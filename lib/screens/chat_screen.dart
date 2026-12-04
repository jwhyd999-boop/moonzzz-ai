import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../brand.dart';

class ChatMessage {
  ChatMessage({required this.fromUser, required this.text, required this.at});
  final bool fromUser;
  final String text;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'u': fromUser,
        't': text,
        'a': at.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        fromUser: j['u'] == true,
        text: (j['t'] ?? '') as String,
        at: DateTime.tryParse((j['a'] ?? '') as String) ?? DateTime.now(),
      );
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _endpoint = 'https://text.pollinations.ai/openai';
  static const _system =
      'You are MoOnZzz AI, a helpful assistant inside an Egyptian creator app. '
      'Answer in the language the user writes in. Be direct and practical. '
      'Never claim you did something you cannot do.';

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _busy = false;
  String? _note;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('chat_history');
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      setState(() {
        _messages
          ..clear()
          ..addAll(list.map(ChatMessage.fromJson));
      });
      _jumpToEnd();
    } catch (_) {}
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chat_history', jsonEncode(_messages.map((m) => m.toJson()).toList()));
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _clear() async {
    setState(() {
      _messages.clear();
      _error = null;
      _note = null;
    });
    await _save();
  }

  /// Pollinations' free tier answers one reply every 45 seconds per IP.
  /// We say that out loud and wait instead of faking a fast answer.
  int _retrySeconds(String body) {
    try {
      final j = jsonDecode(body) as Map<String, dynamic>;
      final msg = (j['error'] as Map?)?['message']?.toString() ?? '';
      final m = RegExp(r'after (\d+)s').firstMatch(msg);
      if (m != null) return int.parse(m.group(1)!);
    } catch (_) {}
    return 45;
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    HapticFeedback.selectionClick();
    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(fromUser: true, text: text, at: DateTime.now()));
      _busy = true;
      _error = null;
      _note = 'بيفكر…';
    });
    _jumpToEnd();
    await _save();

    final history = _messages.length > 13 ? _messages.sublist(_messages.length - 13) : _messages;
    final payload = {
      'model': 'openai',
      'messages': [
        {'role': 'system', 'content': _system},
        for (final m in history) {'role': m.fromUser ? 'user' : 'assistant', 'content': m.text},
      ],
    };

    try {
      var res = await http
          .post(Uri.parse(_endpoint), headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 90));

      if (res.statusCode == 402 || res.statusCode == 429) {
        final wait = _retrySeconds(res.body);
        for (var left = wait; left > 0; left--) {
          if (!mounted) return;
          setState(() => _note = 'الحد المجاني: رد واحد كل ٤٥ ثانية. هستنى $left ث…');
          await Future<void>.delayed(const Duration(seconds: 1));
        }
        if (!mounted) return;
        setState(() => _note = 'بيفكر…');
        res = await http
            .post(Uri.parse(_endpoint), headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload))
            .timeout(const Duration(seconds: 90));
      }

      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      var content = ((body['choices'] as List?)?.first as Map?)?['message']?['content']?.toString().trim();
      content = content
          ?.replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1')
          .replaceAll(RegExp(r'^\s*[*-]\s+', multiLine: true), '• ')
          .replaceAll('`', '')
          .trim();
      final reply = content;
      if (reply == null || reply.isEmpty) {
        throw Exception('رد فاضي');
      }
      setState(() {
        _messages.add(ChatMessage(fromUser: false, text: reply, at: DateTime.now()));
        _note = null;
      });
      HapticFeedback.lightImpact();
      await _save();
    } catch (e) {
      setState(() {
        _error = 'مش قادر أوصل للنموذج دلوقتي: $e';
        _note = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
      _jumpToEnd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? _emptyState()
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: _messages.length + (_busy ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i >= _messages.length) return _thinkingBubble();
                    return _bubble(_messages[i]);
                  },
                ),
        ),
        if (_note != null || _error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              _error ?? _note!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: _error != null ? const Color(0xFFFF8A8A) : Brand.chromeSilver.withValues(alpha: 0.6)),
            ),
          ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 90),
          child: Row(
            children: [
              if (_messages.isNotEmpty)
                IconButton(
                  tooltip: 'مسح المحادثة',
                  onPressed: _busy ? null : _clear,
                  icon: Icon(Icons.delete_outline_rounded, size: 20, color: Brand.chromeSilver.withValues(alpha: 0.5)),
                ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Brand.chromeSilver.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
                  ),
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك…',
                      hintStyle: TextStyle(fontSize: 13, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                height: 48,
                child: FilledButton(
                  onPressed: _busy ? null : _send,
                  style: FilledButton.styleFrom(
                    backgroundColor: Brand.electricBlue,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 0, 30, 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_rounded, size: 40, color: Brand.chromeSilver.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            const Text('محادثة حقيقية، بدون مفتاح', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'النموذج مجاني عبر Pollinations: رد واحد كل ٤٥ ثانية. لو الرد اتأخر، التطبيق بيقولك وبيستنى، مش بيخترع إجابة.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.55)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thinkingBubble() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Brand.chromeSilver.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Brand.electricBlue)),
            const SizedBox(width: 10),
            Text('بيفكر…', style: TextStyle(fontSize: 12, color: Brand.chromeSilver.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }

  Widget _bubble(ChatMessage m) {
    final mine = m.fromUser;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          gradient: mine ? Brand.gradient : null,
          color: mine ? null : Brand.chromeSilver.withValues(alpha: 0.07),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Text(
          m.text,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: mine ? Brand.deepBlack : Brand.softWhite,
            fontWeight: mine ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
