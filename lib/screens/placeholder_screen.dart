import 'package:flutter/material.dart';

import '../brand.dart';
import '../sections.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.section});
  final AppSection section;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Brand.chromeSilver.withValues(alpha: 0.07),
                border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
              ),
              child: Icon(section.icon, size: 30, color: Brand.chromeSilver.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 18),
            Text(section.ar, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'الشاشة دي لسه مش مبنية. المرحلة ${section.phase} في خطة البناء.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 6),
            Text(
              section.noteAr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.45)),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.14)),
              ),
              child: Text(
                'Not built yet · Phase ${section.phase}',
                style: TextStyle(fontSize: 10.5, letterSpacing: 0.4, color: Brand.chromeSilver.withValues(alpha: 0.55)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
