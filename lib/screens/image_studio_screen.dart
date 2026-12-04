import 'dart:typed_data';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../brand.dart';

class ImageStudioScreen extends StatefulWidget {
  const ImageStudioScreen({super.key});
  @override
  State<ImageStudioScreen> createState() => _ImageStudioScreenState();
}

class _ImageStudioScreenState extends State<ImageStudioScreen> {
  final _controller = TextEditingController();
  String _ratio = '1:1';
  bool _busy = false;
  String? _error;
  String? _waitNote;
  Uint8List? _bytes;
  String? _lastPrompt;

  static const _examples = <String>[
    'صورة سينمائية لشارع مصري قديم وقت المغرب',
    'بورتريه نيون لشاب في القاهرة الجديدة',
    'جبال الفيوم في الضباب، ألوان باردة',
    'لوجو بسيط لهلال أزرق كهربائي',
  ];

  static const _sizes = {
    '1:1': [1024, 1024],
    '3:4': [768, 1024],
    '16:9': [1280, 720],
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _buildUrl(String prompt, int seed) {
    final size = _sizes[_ratio] ?? _sizes['1:1']!;
    final params = {
      'width': '${size[0]}',
      'height': '${size[1]}',
      'seed': '$seed',
      'model': 'flux',
      'nologo': 'true',
    };
    final query = params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&');
    return 'https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}?$query';
  }

  static final _arabic = RegExp(r'[\u0600-\u06FF]');

  /// Real translation through Pollinations' text endpoint. Falls back to the
  /// original prompt when it is unreachable - never invents a translation.
  Future<String> _toEnglish(String prompt) async {
    if (!_arabic.hasMatch(prompt)) return prompt;
    try {
      final uri = Uri.parse(
        'https://text.pollinations.ai/${Uri.encodeComponent('Translate to English. Output only the translation, no quotes, no explanation: $prompt')}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        final out = res.body.trim().replaceAll(RegExp(r'''^["']|["']$'''), '').trim();
        if (out.isNotEmpty && out.length < 600) return out;
      }
    } catch (_) {}
    return prompt;
  }

  Future<void> _generate() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _error = 'اكتب وصف الأول');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _error = null;
      _waitNote = 'بنجهز الصورة…';
    });

    String usedPrompt = prompt;
    if (_arabic.hasMatch(prompt)) {
      setState(() => _waitNote = 'بنترجم الوصف للإنجليزي لنتيجة أدق…');
      usedPrompt = await _toEnglish(prompt);
      if (!mounted) return;
      setState(() => _waitNote = 'بنجهز الصورة…');
    }

    final url = _buildUrl(usedPrompt, DateTime.now().millisecondsSinceEpoch % 1000000000);
    try {
      var res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 120));
      if (res.statusCode == 402 || res.statusCode == 429) {
        setState(() => _waitNote = 'الحد المجاني: صورة كل ٤٥ ثانية. بنستنى…');
        await Future<void>.delayed(const Duration(seconds: 45));
        res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 120));
      }
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      setState(() {
        _bytes = res.bodyBytes;
        _lastPrompt = usedPrompt;
        _waitNote = null;
      });
      await _saveToGallery(res.bodyBytes, usedPrompt);
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = 'مشكلة في التوليد: $e';
        _waitNote = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Every generated image is stored on the device and listed in Projects.
  Future<void> _saveToGallery(Uint8List bytes, String prompt) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/moonzzz-${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(bytes);
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('gallery');
      final list = raw == null ? <Map<String, dynamic>>[] : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      list.add({'p': file.path, 'q': prompt, 't': DateTime.now().toIso8601String()});
      final trimmed = list.length > 120 ? list.sublist(list.length - 120) : list;
      await prefs.setString('gallery', jsonEncode(trimmed));
    } catch (_) {
      // Storage is best-effort: a failed save must never break generation.
    }
  }

  Future<void> _share() async {
    final bytes = _bytes;
    if (bytes == null) return;
    HapticFeedback.selectionClick();
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/moonzzz-${DateTime.now().millisecondsSinceEpoch}.jpg';
    await XFile.fromData(bytes, mimeType: 'image/jpeg', name: path.split('/').last).saveTo(path);
    await Share.shareXFiles([XFile(path)], text: _lastPrompt ?? 'MoOnZzz AI');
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
              Text('الوصف', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
              TextField(
                controller: _controller,
                maxLines: 3,
                style: const TextStyle(fontSize: 14.5, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'اكتب اللي في دماغك… مثال: صورة سينمائية لشارع مصري قديم وقت المغرب',
                  hintStyle: TextStyle(fontSize: 13, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.translate_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'الوصف بالعربي بيتترجم تلقائي للإنجليزي - الإنجليزي بيدي نتيجة أدق',
                      style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final r in _sizes.keys)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(r, style: const TextStyle(fontSize: 12)),
                        selected: _ratio == r,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _ratio = r);
                        },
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
            onPressed: _busy ? null : _generate,
            style: FilledButton.styleFrom(
              backgroundColor: Brand.electricBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                : const Text('ولّد الصورة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
        if (_waitNote != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_waitNote!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Brand.chromeSilver.withValues(alpha: 0.65))),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFFFF8A8A))),
          ),
        const SizedBox(height: 16),
        if (_bytes != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.memory(_bytes!, fit: BoxFit.cover),
          ),
        if (_bytes != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: const Text('مشاركة / حفظ'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _generate,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('إعادة'),
                  ),
                ),
              ],
            ),
          ),
        if (_bytes == null && !_busy)
          Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Column(
              children: [
                Icon(Icons.image_rounded, size: 40, color: Brand.chromeSilver.withValues(alpha: 0.3)),
                const SizedBox(height: 8),
                Text(
                  'الصور مجانية وبدون أي مفتاح. الحد ٤٥ ثانية بين كل صورة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Brand.chromeSilver.withValues(alpha: 0.5)),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text('جرّب واحد من دول', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.45))),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ex in _examples)
                      ActionChip(
                        label: Text(ex, style: const TextStyle(fontSize: 11.5)),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _controller.text = ex);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
