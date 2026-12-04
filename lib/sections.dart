import 'package:flutter/material.dart';

class AppSection {
  const AppSection({
    required this.id,
    required this.ar,
    required this.en,
    required this.icon,
    required this.isLive,
    required this.phase,
    required this.noteAr,
    required this.noteEn,
  });

  final String id;
  final String ar;
  final String en;
  final IconData icon;
  final bool isLive;
  final int phase;
  final String noteAr;
  final String noteEn;
}

const sections = <AppSection>[
  AppSection(id: 'home', ar: 'الرئيسية', en: 'Home', icon: Icons.home_rounded, isLive: true, phase: 1,
      noteAr: 'نظرة صادقة على حالة كل قسم.', noteEn: 'An honest status board for every section.'),
  AppSection(id: 'image', ar: 'استوديو الصور', en: 'Image Studio', icon: Icons.image_rounded, isLive: true, phase: 1,
      noteAr: 'توليد صور حقيقي ومجاني بدون مفتاح.', noteEn: 'Real, free, keyless image generation.'),
  AppSection(id: 'settings', ar: 'الإعدادات', en: 'Settings', icon: Icons.settings_rounded, isLive: true, phase: 1,
      noteAr: 'اللغة والمظهر.', noteEn: 'Language and theme.'),
  AppSection(id: 'chat', ar: 'المحادثة الذكية', en: 'AI Chat', icon: Icons.chat_bubble_rounded, isLive: false, phase: 2,
      noteAr: 'محتاجة مزوّد نموذج عبر سيرفر وسيط.', noteEn: 'Needs a model provider behind a proxy.'),
  AppSection(id: 'agents', ar: 'وكلاء الذكاء', en: 'AI Agents', icon: Icons.hub_rounded, isLive: false, phase: 3,
      noteAr: 'فريق وكلاء متعدد.', noteEn: 'Multi-agent team.'),
  AppSection(id: 'factory', ar: 'مصنع البرامج', en: 'Software Factory', icon: Icons.auto_fix_high_rounded, isLive: false, phase: 4,
      noteAr: 'من الفكرة للمشروع.', noteEn: 'Idea to project pipeline.'),
  AppSection(id: 'code', ar: 'معمل الكود', en: 'Code Lab', icon: Icons.code_rounded, isLive: false, phase: 4,
      noteAr: 'محرّر وتنفيذ أكواد.', noteEn: 'Editor and execution.'),
  AppSection(id: 'projects', ar: 'مشاريعي', en: 'My Projects', icon: Icons.folder_rounded, isLive: false, phase: 4,
      noteAr: 'مشاريع محفوظة على الجهاز.', noteEn: 'Projects stored on device.'),
  AppSection(id: 'builder', ar: 'باني التطبيقات', en: 'App Builder', icon: Icons.dashboard_customize_rounded, isLive: false, phase: 5,
      noteAr: 'بناء تطبيقات بالسحب.', noteEn: 'Drag-and-flow app building.'),
  AppSection(id: 'figma', ar: 'استوديو التصميم', en: 'Figma Studio', icon: Icons.palette_rounded, isLive: false, phase: 5,
      noteAr: 'ربط Figma وتصدير التصاميم.', noteEn: 'Figma connection and export.'),
  AppSection(id: 'video', ar: 'استوديو الفيديو', en: 'Video Studio', icon: Icons.movie_rounded, isLive: false, phase: 6,
      noteAr: 'توليد فيديو محتاج مزوّد مدفوع.', noteEn: 'Video needs a paid provider.'),
  AppSection(id: 'voice', ar: 'معمل الصوت', en: 'Voice Lab', icon: Icons.mic_rounded, isLive: false, phase: 6,
      noteAr: 'تحويل النص لصوت.', noteEn: 'Text to speech.'),
  AppSection(id: 'research', ar: 'البحث', en: 'Research', icon: Icons.search_rounded, isLive: false, phase: 7,
      noteAr: 'بحث ويب بمصادر.', noteEn: 'Web research with sources.'),
  AppSection(id: 'documents', ar: 'المستندات', en: 'Documents', icon: Icons.description_rounded, isLive: false, phase: 7,
      noteAr: 'قراءة وتحليل المستندات.', noteEn: 'Document reading and analysis.'),
  AppSection(id: 'accounts', ar: 'الحسابات المتصلة', en: 'Connected Accounts', icon: Icons.link_rounded, isLive: false, phase: 2,
      noteAr: 'ربط GitHub وGoogle.', noteEn: 'GitHub and Google connections.'),
];
