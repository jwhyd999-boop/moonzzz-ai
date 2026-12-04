import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../brand.dart';

/// Video Studio.
///
/// There is no permanently free video model, so this screen does not pretend
/// to have one. It takes the user's own fal.ai key, calls fal's real queue API,
/// and shows the real status while the job runs.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});
  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  static const _model = 'fal-ai/ltx-video';
  static const _queue = 'https://queue.fal.run';

  final _prompt = TextEditingController();
  final _keyField = TextEditingController();
  String? _key;
  bool _busy = false;
  String? _status;
  String? _error;
  String? _videoUrl;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  @override
  void dispose() {
    _prompt.dispose();
    _keyField.dispose();
    super.dispose();
  }

  Future<void> _loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    final k = prefs.getString('fal_key');
    if (k != null && k.isNotEmpty) setState(() => _key = k);
  }

  Future<void> _saveKey() async {
    final k = _keyField.text.trim();
    if (k.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fal_key', k);
    setState(() {
      _key = k;
      _keyField.clear();
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _forgetKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fal_key');
    setState(() => _key = null);
  }

  Future<void> _generate() async {
    final prompt = _prompt.text.trim();
    if (prompt.isEmpty || _key == null) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _error = null;
      _videoUrl = null;
      _status = 'بنبعت الطلب لـ fal…';
    });

    try {
      final submit = await http.post(
        Uri.parse('$_queue/$_model'),
        headers: {'Authorization': 'Key $_key', 'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': prompt, 'aspect_ratio': '16:9'}),
      ).timeout(const Duration(seconds: 60));

      if (submit.statusCode != 200) {
        throw Exception('fal رفض الطلب (HTTP ${submit.statusCode}): ${submit.body.substring(0, submit.body.length.clamp(0, 200))}');
      }
      final reqId = (jsonDecode(submit.body) as Map)['request_id']?.toString();
      if (reqId == null) throw Exception('مفيش request_id في الرد');

      setState(() => _status = 'الفيديو بيتعمل… (ده بياخد دقيقة أو أكتر)');
      for (var i = 0; i < 40; i++) {
        await Future<void>.delayed(const Duration(seconds: 6));
        final st = await http.get(
          Uri.parse('$_queue/$_model/requests/$reqId/status'),
          headers: {'Authorization': 'Key $_key'},
        ).timeout(const Duration(seconds: 30));
        final s = (jsonDecode(st.body) as Map)['status']?.toString() ?? '';
        if (!mounted) return;
        setState(() => _status = 'الفيديو بيتعمل… ($s)');
        if (s == 'COMPLETED') break;
        if (s == 'FAILED' || s == 'ERROR') throw Exception('fal قال إن المهمة فشلت');
      }

      final res = await http.get(
        Uri.parse('$_queue/$_model/requests/$reqId'),
        headers: {'Authorization': 'Key $_key'},
      ).timeout(const Duration(seconds: 30));
      final url = (jsonDecode(res.body) as Map)['video']?['url']?.toString();
      if (url == null) throw Exception('خلص بس مفيش رابط فيديو في الرد');

      setState(() {
        _videoUrl = url;
        _status = null;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = '$e';
        _status = null;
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Brand.cosmicViolet.withValues(alpha: 0.18), Brand.electricBlue.withValues(alpha: 0.1)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الفيديو مش مجاني في أي مكان', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'مفيش مزوّد فيديو مجاني بشكل دائم. الشاشة دي بتشتغل بمفتاحك إنت من fal.ai، وبتكلفة على حسابك (حوالي ٢٠ سنت للفيديو). من غير مفتاح، مفيش توليد — ومش هنقولك إن فيه.',
                style: TextStyle(fontSize: 12, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_key == null) ...[
          Text('مفتاح fal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Brand.chromeSilver.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
            ),
            child: TextField(
              controller: _keyField,
              obscureText: true,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'key_id:key_secret',
                hintStyle: TextStyle(fontSize: 13, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _saveKey,
              style: FilledButton.styleFrom(
                backgroundColor: Brand.electricBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('احفظ المفتاح على الجهاز', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => launchUrl(Uri.parse('https://fal.ai/dashboard/keys')),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('هات مفتاح من fal.ai', style: TextStyle(fontSize: 12.5)),
          ),
        ] else ...[
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 15, color: const Color(0xFF34D399)),
              const SizedBox(width: 6),
              const Text('المفتاح محفوظ على جهازك', style: TextStyle(fontSize: 12)),
              const Spacer(),
              TextButton(onPressed: _forgetKey, child: const Text('امسحه', style: TextStyle(fontSize: 12))),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Brand.chromeSilver.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
            ),
            child: TextField(
              controller: _prompt,
              maxLines: 4,
              minLines: 2,
              style: const TextStyle(fontSize: 14, height: 1.6),
              decoration: InputDecoration(
                hintText: 'اوصف الفيديو… مثال: شارع مصري قديم وقت المغرب، حركة كاميرا بطيئة',
                hintStyle: TextStyle(fontSize: 12.5, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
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
                  : const Text('ولّد فيديو', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_status!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Brand.chromeSilver.withValues(alpha: 0.65))),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFFFF8A8A))),
            ),
          if (_videoUrl != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Brand.chromeSilver.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text('الفيديو جاهز', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      onPressed: () => launchUrl(Uri.parse(_videoUrl!), mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.play_circle_rounded, size: 20),
                      label: const Text('افتح الفيديو'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}
