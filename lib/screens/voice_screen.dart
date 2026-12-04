import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../brand.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});
  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final _controller = TextEditingController();
  final _tts = FlutterTts();
  bool _speaking = false;
  String _lang = 'ar';
  double _rate = 0.5;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.text = 'أهلاً بيك في MoOnZzz. اكتب أي حاجة وهسمعها لك بصوت واضح.';
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setErrorHandler((msg) {
      if (mounted) setState(() {
        _speaking = false;
        _error = 'الجهاز مش قادر يشغّل الصوت: $msg';
      });
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _error = null;
      _speaking = true;
    });
    try {
      await _tts.stop();
      await _tts.setLanguage(_lang == 'ar' ? 'ar-EG' : 'en-US');
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      await _tts.speak(text);
    } catch (e) {
      setState(() {
        _error = 'الصوت مش متاح على الجهاز ده: $e';
        _speaking = false;
      });
    }
  }

  Future<void> _stop() async {
    await _tts.stop();
    if (mounted) setState(() => _speaking = false);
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
                maxLines: 6,
                minLines: 3,
                style: const TextStyle(fontSize: 14.5, height: 1.7),
                decoration: InputDecoration(
                  hintText: 'اكتب النص اللي عايز تسمعه…',
                  hintStyle: TextStyle(fontSize: 13, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.memory_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'الصوت بيتولد على جهازك نفسه (TTS). مفيش سيرفر ومفيش مفتاح ومفيش تكلفة.',
                      style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final l in const {'ar': 'عربي', 'en': 'English'}.entries)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(l.value, style: const TextStyle(fontSize: 12)),
                        selected: _lang == l.key,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _lang = l.key);
                        },
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  Text('السرعة', style: TextStyle(fontSize: 11, color: Brand.chromeSilver.withValues(alpha: 0.55))),
                  Expanded(
                    child: Slider(
                      value: _rate,
                      min: 0.25,
                      max: 0.85,
                      divisions: 12,
                      activeColor: Brand.electricBlue,
                      onChanged: (v) => setState(() => _rate = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _speaking ? null : _speak,
                  style: FilledButton.styleFrom(
                    backgroundColor: Brand.electricBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(_speaking ? 'بيتكلم…' : 'اسمع النص', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 54,
              width: 70,
              child: OutlinedButton(
                onPressed: _speaking ? _stop : null,
                style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                child: const Icon(Icons.stop_rounded),
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFFFF8A8A))),
          ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Brand.chromeSilver.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('اللي لسه مش موجود', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'تغيير الصوت لأصوات مشهورة (Voice cloning) محتاج مزوّد مدفوع زي ElevenLabs. مش مبني هنا، ومش هتلاقي زر بيدّعي إنه شغال.',
                style: TextStyle(fontSize: 11.5, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.55)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
