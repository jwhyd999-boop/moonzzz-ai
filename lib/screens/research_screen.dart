import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../brand.dart';

/// Research: real Wikipedia search, real article links.
///
/// It does not summarise from a language model and pretend the result is
/// sourced. Every row here is an actual article you can open.
class ResearchScreen extends StatefulWidget {
  const ResearchScreen({super.key});
  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  final _controller = TextEditingController();
  final List<_Hit> _hits = [];
  bool _busy = false;
  bool _english = false;
  String? _error;
  bool _searched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _host => _english ? 'en.wikipedia.org' : 'ar.wikipedia.org';

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _busy = true;
      _error = null;
      _hits.clear();
      _searched = true;
    });
    try {
      final uri = Uri.parse(
        'https://$_host/w/api.php?action=query&list=search&srsearch=${Uri.encodeQueryComponent(q)}'
        '&format=json&srlimit=12&origin=*',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final list = ((body['query'] as Map?)?['search'] as List?) ?? [];
      setState(() {
        _hits.addAll(list.map((e) {
          final m = e as Map<String, dynamic>;
          return _Hit(
            title: (m['title'] ?? '').toString(),
            snippet: (m['snippet'] ?? '')
                .toString()
                .replaceAll(RegExp(r'<[^>]+>'), '')
                .replaceAll('&quot;', '"')
                .replaceAll('&amp;', '&')
                .trim(),
          );
        }));
      });
      if (_hits.isEmpty) setState(() => _error = 'مفيش نتايج للبحث ده');
    } catch (e) {
      setState(() => _error = 'مش قادر أوصل للبحث: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(String title) async {
    final url = 'https://$_host/wiki/${Uri.encodeComponent(title.replaceAll(' ', '_'))}';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Brand.chromeSilver.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
                      ),
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'ابحث في ويكيبيديا…',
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
                      onPressed: _busy ? null : _search,
                      style: FilledButton.styleFrom(
                        backgroundColor: Brand.electricBlue,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.search_rounded, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('عربي', style: TextStyle(fontSize: 12)),
                    selected: !_english,
                    onSelected: (_) => setState(() => _english = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('English', style: TextStyle(fontSize: 12)),
                    selected: _english,
                    onSelected: (_) => setState(() => _english = true),
                  ),
                  const Spacer(),
                  Text(
                    'مصادر حقيقية',
                    style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.4)),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFFFF8A8A))),
          ),
        Expanded(
          child: !_searched
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(30, 0, 30, 80),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_rounded, size: 40, color: Brand.chromeSilver.withValues(alpha: 0.3)),
                        const SizedBox(height: 12),
                        const Text('بحث بمصادر مفتوحة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          'البحث بيقرأ من ويكيبيديا مباشرة، وكل نتيجة بتفتح المقال الأصلي. مفيش ملخص مخترع ومفيش مصدر ملفّق.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.55)),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  itemCount: _hits.length,
                  itemBuilder: (context, i) {
                    final h = _hits[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _open(h.title),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Brand.chromeSilver.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(h.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                  ),
                                  Icon(Icons.open_in_new_rounded, size: 15, color: Brand.chromeSilver.withValues(alpha: 0.4)),
                                ],
                              ),
                              if (h.snippet.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  h.snippet,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11.5, height: 1.6, color: Brand.chromeSilver.withValues(alpha: 0.6)),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Hit {
  _Hit({required this.title, required this.snippet});
  final String title;
  final String snippet;
}
