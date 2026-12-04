import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand.dart';

/// Projects: everything you generated on this device, stored locally.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('gallery');
    final list = <Map<String, dynamic>>[];
    if (raw != null) {
      try {
        list.addAll((jsonDecode(raw) as List).cast<Map<String, dynamic>>());
      } catch (_) {}
    }
    // Drop entries whose file disappeared so the grid never shows broken tiles.
    final alive = <Map<String, dynamic>>[];
    for (final it in list) {
      final p = it['p']?.toString();
      if (p != null && File(p).existsSync()) alive.add(it);
    }
    if (alive.length != list.length) {
      await prefs.setString('gallery', jsonEncode(alive));
    }
    if (!mounted) return;
    setState(() {
      _items = alive.reversed.toList();
      _loading = false;
    });
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final p = item['p']?.toString();
    if (p != null) {
      final f = File(p);
      if (f.existsSync()) f.deleteSync();
    }
    final prefs = await SharedPreferences.getInstance();
    _items.remove(item);
    await prefs.setString('gallery', jsonEncode(_items.reversed.toList()));
    if (mounted) setState(() {});
  }

  void _open(Map<String, dynamic> item) {
    final p = item['p']?.toString();
    if (p == null) return;
    showDialog(
      context: context,
      barrierColor: Brand.deepBlack.withValues(alpha: 0.92),
      builder: (context) => Dialog(
        backgroundColor: Brand.midnightNavy,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Image.file(File(p), fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (item['q'] ?? '').toString(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, height: 1.6, color: Brand.chromeSilver.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Share.shareXFiles([XFile(p)], text: (item['q'] ?? '').toString()),
                          icon: const Icon(Icons.ios_share_rounded, size: 17),
                          label: const Text('مشاركة'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _delete(item);
                            HapticFeedback.mediumImpact();
                          },
                          icon: const Icon(Icons.delete_outline_rounded, size: 17),
                          label: const Text('حذف'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 80),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_rounded, size: 40, color: Brand.chromeSilver.withValues(alpha: 0.3)),
              const SizedBox(height: 12),
              const Text('مفيش حاجة محفوظة لسه', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'كل صورة بتولّدها في استوديو الصور بتتحفظ هنا تلقائي على جهازك، وتفضل موجودة بعد ما تقفل التطبيق.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.7, color: Brand.chromeSilver.withValues(alpha: 0.55)),
              ),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemCount: _items.length,
      itemBuilder: (context, i) {
        final it = _items[i];
        return InkWell(
          onTap: () => _open(it),
          borderRadius: BorderRadius.circular(18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(it['p'].toString()), fit: BoxFit.cover),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xCC000000)],
                      ),
                    ),
                    child: Text(
                      (it['q'] ?? '').toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
