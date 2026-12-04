import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../brand.dart';
import '../sections.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpen});
  final void Function(String id) onOpen;

  @override
  Widget build(BuildContext context) {
    final live = sections.where((s) => s.isLive).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Brand.electricBlue.withValues(alpha: 0.22), Brand.cosmicViolet.withValues(alpha: 0.14)],
            ),
            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('MoOnZzz AI', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
              const SizedBox(height: 6),
              Text(Brand.taglineAr, style: TextStyle(fontSize: 12.5, color: Brand.chromeSilver.withValues(alpha: 0.75))),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Stat(label: 'شغال', value: '$live'),
                  const SizedBox(width: 18),
                  _Stat(label: 'المرحلة الأولى', value: '1'),
                  const SizedBox(width: 18),
                  _Stat(label: 'أقسام', value: '${sections.length}'),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, curve: Curves.easeOutCubic),
        const SizedBox(height: 18),
        Text('كل الأقسام', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Brand.chromeSilver.withValues(alpha: 0.6), letterSpacing: 0.6)),
        const SizedBox(height: 10),
        ...sections.asMap().entries.map((entry) {
          final i = entry.key;
          final s = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SectionCard(section: s, onTap: () => onOpen(s.id)),
          ).animate(delay: (30 * i).ms).fadeIn(duration: 260.ms).slideY(begin: 0.05, curve: Curves.easeOut);
        }),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(fontSize: 10.5, color: Brand.chromeSilver.withValues(alpha: 0.6))),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.onTap});
  final AppSection section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Brand.chromeSilver.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: section.isLive ? Brand.gradient : null,
                color: section.isLive ? null : Brand.chromeSilver.withValues(alpha: 0.08),
              ),
              child: Icon(section.icon, size: 20, color: section.isLive ? Brand.deepBlack : Brand.chromeSilver.withValues(alpha: 0.55)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.ar, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    section.isLive ? section.noteAr : 'لم يُبنَ بعد · المرحلة ${section.phase}',
                    style: TextStyle(fontSize: 11, color: Brand.chromeSilver.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            Icon(
              section.isLive ? Icons.chevron_left_rounded : Icons.lock_outline_rounded,
              size: 18,
              color: Brand.chromeSilver.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}
