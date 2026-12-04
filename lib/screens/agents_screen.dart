import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai.dart';
import '../brand.dart';

/// AI Agents: three real agents that hand work to each other.
///
/// Planner drafts a plan, Critic attacks it, Writer produces the final answer.
/// Each step is a real model call with its own system prompt, so what you read
/// is what the model actually said - not a script.
class AgentsScreen extends StatefulWidget {
  const AgentsScreen({super.key});
  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentStep {
  _AgentStep(this.name, this.role, this.icon);
  final String name;
  final String role;
  final IconData icon;
  String? output;
  bool running = false;
}

class _AgentsScreenState extends State<AgentsScreen> {
  final _task = TextEditingController();
  final List<_AgentStep> _steps = [
    _AgentStep('المخطِّط', 'يقسّم المهمة لخطة عملية', Icons.account_tree_rounded),
    _AgentStep('الناقد', 'يدوّر على الثغرات ويصحّح الخطة', Icons.gavel_rounded),
    _AgentStep('الكاتب', 'يطلع النتيجة النهائية', Icons.edit_note_rounded),
  ];
  bool _busy = false;
  String? _note;
  String? _error;

  @override
  void dispose() {
    _task.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final task = _task.text.trim();
    if (task.isEmpty || _busy) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _error = null;
      _note = null;
      for (final s in _steps) {
        s.output = null;
        s.running = false;
      }
    });

    try {
      final systems = <String>[
        'You are the planner in a three-agent team. Break the user task into a short, concrete plan. '
            'Answer in the language of the task. Maximum 6 lines. No preamble.',
        'You are the critic. You receive a task and a plan. Point out what is weak, wrong or missing, '
            'then give the corrected plan. Answer in the language of the task. Maximum 8 lines.',
        'You are the writer. You receive a task, a plan and a critique. Produce the final answer the user '
            'can act on today. Answer in the language of the task. Be concrete, no filler.',
      ];

      var context = task;
      for (var i = 0; i < _steps.length; i++) {
        if (!mounted) return;
        setState(() {
          _steps[i].running = true;
          _note = '${_steps[i].name} بيشتغل…';
        });
        final out = await Ai.ask(
          [
            {'role': 'system', 'content': systems[i]},
            {'role': 'user', 'content': context},
          ],
          onWait: (left) {
            if (!mounted) return;
            setState(() => _note = left > 0 ? 'الحد المجاني: هستنى $left ث قبل ${_steps[i].name}…' : '${_steps[i].name} بيشتغل…');
          },
        );
        if (!mounted) return;
        setState(() {
          _steps[i].output = out;
          _steps[i].running = false;
          _note = null;
        });
        context = '$context\n\n--- ${_steps[i].name} ---\n$out';
      }
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _error = 'الفريق وقف: $e';
        _note = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          for (final s in _steps) {
            s.running = false;
          }
        });
      }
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
              Text('المهمة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6))),
              TextField(
                controller: _task,
                maxLines: 4,
                minLines: 2,
                style: const TextStyle(fontSize: 14, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'مثال: عايز أطلق صفحة بيع لمشروع صغير الأسبوع الجاي',
                  hintStyle: TextStyle(fontSize: 12.5, color: Brand.chromeSilver.withValues(alpha: 0.35)),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.groups_rounded, size: 13, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '٣ وكلاء حقيقيين بالتتابع، كل واحد بياخد مخرَج اللي قبله. الحد المجاني: طلب كل ٤٥ ثانية، فالمهمة بتاخد وقت.',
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
                : const Text('شغّل الفريق', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
        const SizedBox(height: 8),
        for (final s in _steps)
          if (s.running || s.output != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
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
                        Icon(s.icon, size: 16, color: Brand.electricBlue),
                        const SizedBox(width: 8),
                        Text(s.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.role,
                            style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.45)),
                          ),
                        ),
                        if (s.running)
                          const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                      ],
                    ),
                    if (s.output != null) ...[
                      const SizedBox(height: 8),
                      SelectableText(s.output!, style: const TextStyle(fontSize: 12.5, height: 1.8)),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
