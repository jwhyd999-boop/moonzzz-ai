import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brand.dart';
import 'sections.dart';
import 'screens/agents_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/code_lab_screen.dart';
import 'screens/factory_screen.dart';
import 'screens/documents_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/research_screen.dart';
import 'screens/video_screen.dart';
import 'screens/voice_screen.dart';
import 'screens/home_screen.dart';
import 'screens/image_studio_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const MoonzzzApp());
}

class AppState extends ChangeNotifier {
  bool dark = true;
  bool arabic = true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    dark = prefs.getBool('dark') ?? true;
    arabic = prefs.getString('lang') != 'en';
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', value);
  }

  Future<void> setArabic(bool value) async {
    arabic = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', value ? 'ar' : 'en');
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class MoonzzzApp extends StatefulWidget {
  const MoonzzzApp({super.key});
  @override
  State<MoonzzzApp> createState() => _MoonzzzAppState();
}

class _MoonzzzAppState extends State<MoonzzzApp> {
  final _state = AppState()..load();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            title: Brand.name,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(dark: _state.dark),
            locale: Locale(_state.arabic ? 'ar' : 'en'),
            builder: (context, child) => Directionality(
              textDirection: _state.arabic ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const SplashGate(),
          );
        },
      ),
    );
  }
}

/// Cinematic opening, then the honest entry screen. No fake authentication.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  bool _entered = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_entered) return const AppShell();
    final fade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.55, curve: Curves.easeOut));
    final rise = CurvedAnimation(parent: _controller, curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0.4, -0.6), radius: 1.3, colors: [Color(0x33547CFF), Brand.deepBlack]),
        ),
        child: Center(
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(rise),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CrescentMark(size: 108, glow: true),
                  const SizedBox(height: 22),
                  const Text(Brand.name, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  Text(Brand.taglineAr, style: TextStyle(color: Brand.chromeSilver.withValues(alpha: 0.7), fontSize: 13)),
                  const SizedBox(height: 44),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Brand.electricBlue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              setState(() => _entered = true);
                            },
                            child: const Text('ابدأ الآن · Start', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'المصادقة الحقيقية مش مبنية في المرحلة الأولى. الدخول هنا محلي على جهازك فقط — مفيش حساب ولا سيرفر.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, height: 1.6, color: Brand.chromeSilver.withValues(alpha: 0.55)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Deep link for web builds and screenshots: ?section=voice opens that
    // section directly. Native builds ignore it.
    final wanted = Uri.base.queryParameters['section'];
    if (wanted != null) {
      final i = sections.indexWhere((s) => s.id == wanted);
      if (i >= 0) _index = i;
    }
  }
  static const _primary = ['home', 'image', 'chat', 'settings'];

  void _open(String id) {
    final i = sections.indexWhere((s) => s.id == id);
    if (i >= 0) setState(() => _index = i);
  }

  Widget _body() {
    final section = sections[_index];
    switch (section.id) {
      case 'home':
        return HomeScreen(onOpen: _open);
      case 'image':
        return const ImageStudioScreen();
      case 'settings':
        return const SettingsScreen();
      case 'chat':
        return const ChatScreen();
      case 'voice':
        return const VoiceScreen();
      case 'video':
        return const VideoScreen();
      case 'research':
        return const ResearchScreen();
      case 'documents':
        return const DocumentsScreen();
      case 'projects':
        return const ProjectsScreen();
      case 'agents':
        return const AgentsScreen();
      case 'factory':
        return const FactoryScreen();
      case 'code':
        return const CodeLabScreen();
      default:
        return PlaceholderScreen(section: section);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isRtl = state.arabic;
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            const CrescentMark(size: 26),
            const SizedBox(width: 8),
            Text(sections[_index].ar, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isRtl ? 'كل الأقسام' : 'All sections',
            onPressed: () => _showSectionsSheet(context),
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: KeyedSubtree(key: ValueKey(_index), child: _body()),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x0008090E), Color(0xE608090E), Color(0xFF08090E)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        padding: const EdgeInsets.only(top: 26),
        child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: Brand.midnightNavy.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Brand.chromeSilver.withValues(alpha: 0.12)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final id in _primary)
                _NavItem(
                  section: sections.firstWhere((s) => s.id == id),
                  selected: sections[_index].id == id,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _open(id);
                  },
                ),
              _NavItem(
                section: const AppSection(id: 'more', ar: 'الكل', en: 'All', icon: Icons.apps_rounded, isLive: false, phase: 0, noteAr: '', noteEn: ''),
                selected: false,
                onTap: () => _showSectionsSheet(context),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _showSectionsSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Brand.midnightNavy,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (context, controller) => ListView.builder(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          itemCount: sections.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: Brand.chromeSilver.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(2)),
                ),
              );
            }
            final s = sections[i - 1];
            return ListTile(
              leading: Icon(s.icon, color: s.isLive ? Brand.electricBlue : Brand.chromeSilver.withValues(alpha: 0.5)),
              title: Text(s.ar, style: const TextStyle(fontSize: 14)),
              subtitle: Text(s.isLive ? 'شغال' : 'المرحلة ${s.phase}', style: TextStyle(fontSize: 11, color: Brand.chromeSilver.withValues(alpha: 0.55))),
              trailing: s.isLive ? const Icon(Icons.check_circle, color: Color(0xFF34D399), size: 18) : null,
              onTap: () {
                Navigator.of(context).pop();
                _open(s.id);
              },
            );
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.section, required this.selected, required this.onTap});
  final AppSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Brand.softWhite : Brand.chromeSilver.withValues(alpha: 0.5);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Brand.electricBlue.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(section.icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(section.ar, style: TextStyle(fontSize: 9.5, color: color)),
          ],
        ),
      ),
    );
  }
}
