import 'package:flutter/material.dart';

import '../models/palm.dart';
import '../services/storage/store_scope.dart';
import '../theme/app_theme.dart';

/// نخيلي — النخل المحفوظ، وكل نخلة ليها سجل.
class PalmFileScreen extends StatelessWidget {
  const PalmFileScreen({super.key, this.embedded = false});

  final bool embedded;

  Future<void> _addPalm(BuildContext context) async {
    final name = TextEditingController(text: 'نخلة');
    final variety = TextEditingController(text: 'برتمودا');
    final plot = TextEditingController(text: 'حوض 7');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نخلة جديدة', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(controller: variety, decoration: const InputDecoration(labelText: 'الصنف')),
            TextField(controller: plot, decoration: const InputDecoration(labelText: 'الحوض')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('أضف')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await StoreScope.of(context).addPalm(Palm(
      id: 'palm-${DateTime.now().millisecondsSinceEpoch}',
      name: name.text.trim().isEmpty ? 'نخلة' : name.text.trim(),
      variety: variety.text.trim(),
      plot: plot.text.trim(),
      createdAt: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final palms = StoreScope.of(context).palms;

    return Scaffold(
      backgroundColor: AppColors.sand,
      appBar: embedded
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('نخيلي',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
              foregroundColor: AppColors.ink,
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPalm(context),
        backgroundColor: AppColors.g800,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('نخلة', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: palms.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(34),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.eco_outlined, size: 46, color: Color(0xFFB6BFB8)),
                    SizedBox(height: 14),
                    Text('مفيش نخل مسجّل',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('سجّل نخلة، أو أضفها من شاشة الفحص عشان سجلها يبدأ.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.muted, height: 1.7, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20, embedded ? 8 : 4, 20, 120),
              itemCount: palms.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final p = palms[i];
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PalmDetailScreen(palmId: p.id)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(p.name,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                            ),
                            Text('${p.health}%',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: p.health < 85 ? AppColors.amber : AppColors.g600)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('${p.variety} · ${p.plot}',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: p.health / 100,
                            minHeight: 5,
                            backgroundColor: const Color(0xFFEFE9DA),
                            valueColor: AlwaysStoppedAnimation(
                                p.health < 85 ? AppColors.amber : AppColors.g500),
                          ),
                        ),
                        if (p.events.isNotEmpty) ...[
                          const SizedBox(height: 9),
                          Text('آخر حدث: ${p.events.first.title}',
                              style: const TextStyle(
                                  fontSize: 10.5, color: Color(0xFF9AA79F), fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// تفاصيل نخلة وسجلها.
class PalmDetailScreen extends StatelessWidget {
  const PalmDetailScreen({super.key, required this.palmId});

  final String palmId;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final palm = store.palms.where((p) => p.id == palmId).firstOrNull;

    if (palm == null) {
      return const Scaffold(body: Center(child: Text('النخلة مش موجودة')));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(palm.name, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
        foregroundColor: AppColors.ink,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                      color: AppColors.g100, borderRadius: BorderRadius.circular(18)),
                  child: const Icon(Icons.eco_outlined, color: AppColors.g700, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${palm.variety} · ${palm.plot}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('الصحة ${palm.health}%',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('سجل النخلة',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted)),
          const SizedBox(height: 10),
          if (palm.events.isEmpty)
            const Text('مفيش أحداث لسه — أي فحص أو علاج هيتسجل هنا.',
                style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.7)),
          for (final e in palm.events)
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1EBDE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  if (e.note.isNotEmpty)
                    Text(e.note,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text('${e.at.day}/${e.at.month}/${e.at.year}',
                      style: const TextStyle(
                          fontSize: 9.5, color: Color(0xFFB6BFB8), fontWeight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
