import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../brand.dart';
import '../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      children: [
        _Card(
          child: SwitchListTile(
            value: state.dark,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              state.setDark(v);
            },
            title: const Text('المظهر الليلي', style: TextStyle(fontSize: 14)),
            subtitle: const Text('Dark mode', style: TextStyle(fontSize: 11)),
          ),
        ),
        const SizedBox(height: 10),
        _Card(
          child: SwitchListTile(
            value: state.arabic,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              state.setArabic(v);
            },
            title: const Text('العربية', style: TextStyle(fontSize: 14)),
            subtitle: const Text('Arabic / English', style: TextStyle(fontSize: 11)),
          ),
        ),
        const SizedBox(height: 10),
        _Card(
          child: ListTile(
            title: const Text('الحساب', style: TextStyle(fontSize: 14)),
            subtitle: Text(
              'مفيش مصادقة حقيقية في المرحلة الأولى. كل حاجة محلية على الجهاز.',
              style: TextStyle(fontSize: 11.5, height: 1.6, color: Brand.chromeSilver.withValues(alpha: 0.6)),
            ),
            trailing: const Icon(Icons.lock_outline_rounded, size: 18),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'MoOnZzz AI · ${Brand.credit}',
            style: TextStyle(fontSize: 11, color: Brand.chromeSilver.withValues(alpha: 0.45)),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Brand.chromeSilver.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.1)),
      ),
      child: child,
    );
  }
}
