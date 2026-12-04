import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai.dart';
import '../brand.dart';

/// Software Factory: an idea becomes a written spec you can hand to anyone.
/// The model writes the spec; nothing is executed and the screen says so.
class FactoryScreen extends StatefulWidget {
  const FactoryScreen({super.key});
  @override
  State<FactoryScreen> createState() => _FactoryScreenState();
}

class _FactoryScreenState extends State<FactoryScreen> {
  final _idea = TextEditingController();
  bool _busy = false;
  String? _spec;
  String? _note;
  String? _error;

  @override
  void dispose() {
    _idea.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final idea = _idea.text.trim();
    if (idea.isEmpty || _busy) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _error = null;
      _spec = null;
      _note = 'بنكتب المواصفات…';
    });
    try {
      final out = await Ai.ask(
        [
          {
            'role': 'system',
            'content': 'You are a product engineer. Turn the idea into a buildable spec. '
                'Output exactly these sections, short lines, no filler: '
                '1) الهدف, 2) المستخدم, 3) أهم ٥ خصائص, 4) الستاك المقترح, 5) أول ٣ خطوات تنفيذ, 6) أكبر خطر. '
                'Answer in the language of the idea.',
          },
          {'role': 'user', 'content': idea},
        ],
        onWait: (left) {
          if (!mounted) return;
          setState(() => _note = left > 0 ? 'الحد المجاني: هستنى $left ث…' : 'بنكتب المواصفات…');
        },
      );
      if (!mounted) return;
      setState(() {
        _spec = out;
        _note = null;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = 'مش قادر أكتب المواصفات: $e';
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
              Text('الفكرة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
              TextField(
                controller: _idea,
                maxLines: 4,
                minLines: 2,
                style: const TextStyle(fontSize: 14, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'مثال: تطبيق يوصّل طلبات القهوة لمكاتب وسط البلد',
                  hintStyle: TextStyle(fontSize: 12.5, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.receipt_long_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'المصنع بيكتب مواصفات كاملة تقدر تسلّمها لأي مبرمج. توليد الكود الفعلي وتشغيله مش مبني هنا.',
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
                : const Text('اكتب المواصفات', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
        if (_spec != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Brand.chromeSilver.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(_spec!, style: const TextStyle(fontSize: 13, height: 1.9)),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _spec!));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('المواصفات اتنسخت'), duration: Duration(seconds: 2)),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('انسخ المواصفات', style: TextStyle(fontSize: 12.5)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
