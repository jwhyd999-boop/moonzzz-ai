import 'package:flutter/material.dart';

/// MoOnZzz AI brand tokens — values come from the founder's spec.
class Brand {
  static const midnightNavy = Color(0xFF090D1C);
  static const deepBlack = Color(0xFF08090E);
  static const chromeSilver = Color(0xFFDCE3F2);
  static const electricBlue = Color(0xFF547CFF);
  static const cosmicViolet = Color(0xFF9366FF);
  static const softWhite = Color(0xFFF7F8FC);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [chromeSilver, electricBlue, cosmicViolet],
  );

  static const name = 'MoOnZzz AI';
  static const taglineAr = 'فكّر أبعد. ابتكر بلا حدود.';
  static const taglineEn = 'THINK BEYOND. CREATE WITHOUT LIMITS.';
  static const credit = 'Designed by Mina Monir';
}

class CrescentMark extends StatelessWidget {
  const CrescentMark({super.key, this.size = 40, this.glow = false});
  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (glow)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Brand.electricBlue.withValues(alpha: 0.45), blurRadius: size * 0.7, spreadRadius: size * 0.05),
                ],
              ),
            ),
          CustomPaint(size: Size.square(size), painter: _CrescentPainter()),
        ],
      ),
    );
  }
}

class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = Brand.gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    final full = Path()
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: size.width * 0.44));
    final bite = Path()
      ..addOval(Rect.fromCircle(
        center: size.center(Offset.zero) + Offset(size.width * 0.2, -size.width * 0.16),
        radius: size.width * 0.4,
      ));
    final crescent = Path.combine(PathOperation.difference, full, bite);
    canvas.drawPath(crescent, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

ThemeData buildTheme({required bool dark}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.electricBlue,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: Brand.electricBlue,
    secondary: Brand.cosmicViolet,
    surface: dark ? Brand.midnightNavy : Brand.softWhite,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? Brand.midnightNavy : Brand.softWhite,
    fontFamily: 'Roboto',
    textTheme: Typography.material2021(platform: TargetPlatform.android).white.apply(
          bodyColor: dark ? Brand.softWhite : Brand.midnightNavy,
          displayColor: dark ? Brand.softWhite : Brand.midnightNavy,
        ),
  );
}
