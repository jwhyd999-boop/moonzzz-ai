import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai.dart';
import '../brand.dart';

/// Code Lab: describe what you want, get real code back, copy it.
/// Running code on the device is not built and the screen states that.
class CodeLabScreen extends StatefulWidget {
  const CodeLabScreen({super.key});
  @override
  State<CodeLabScreen> createState() => _CodeLabScreenState();
}

class _CodeLabScreenState extends State<CodeLabScreen> {
  final _ask = TextEditingController();
  bool _busy = false;
  String? _code;
  String? _note;
  String? _error;
  String _lang = 'Dart';

  @override
  void dispose() {
    _ask.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final ask = _ask.text.trim();
    if (ask.isEmpty || _busy) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _error = null;
      _code = null;
      _note = 'بنكتب الكود…';
    });
    try {
      final out = await Ai.ask(
        [
          {
            'role': 'system',
            'content': 'You are a senior engineer. Write short, correct $_lang code for the request. '
                'Output code only, no explanations, no markdown fences. Add brief comments where useful.',
          },
          {'role': 'user', 'content': ask},
        ],
        onWait: (left) {
          if (!mounted) return;
          setState(() => _note = left > 0 ? 'الحد المجاني: هستنى $left ث…' : 'بنكتب الكود…');
        },
      );
      if (!mounted) return;
      setState(() {
        _code = out;
        _note = null;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = 'مش قادر أكتب الكود: $e';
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
              Text('عايز كود إيه؟', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
              TextField(
                controller: _ask,
                maxLines: 4,
                minLines: 2,
                style: const TextStyle(fontSize: 14, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'مثال: دالة بايثون تقرأ CSV وترجع أعلى ٥ صفوف بالمبيعات',
                  hintStyle: TextStyle(fontSize: 12.5, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final l in const ['Dart', 'Python', 'JavaScript', 'SQL'])
                    ChoiceChip(
                      label: Text(l, style: const TextStyle(fontSize: 11.5)),
                      selected: _lang == l,
                      onSelected: (_) => setState(() => _lang = l),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'تنفيذ الكود على الجهاز مش مبني. الشاشة دي بتكتب كود وتنسخه، مش بتشغّله.',
                      style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy ? null : _run,
            style: FilledButton.styleFrom(
              backgroundColor: Brand.electricBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                : const Text('اكتب الكود', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
        if (_code != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Brand.deepBlack,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_lang, style: TextStyle(fontSize: 10.5, letterSpacing: 0.5, color: Brand.electricBlue.withValues(alpha: 0.9))),
                    const Spacer(),
                    InkWell(
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: _code!));
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('الكود اتنسخ'), duration: Duration(seconds: 2)),
                        );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.copy_rounded, size: 15, color: Brand.chromeSilver.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Text('نسخ', style: TextStyle(fontSize: 11.5, color: Brand.chromeSilver.withValues(alpha: 0.6))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SelectableText(
                  _code!,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.6, color: Brand.softWhite),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
