import 'dart:io';

import 'package:flutter/material.dart';

import '../models/diagnosis.dart';
import '../models/diagnosis_record.dart';
import '../models/palm.dart';
import '../services/diagnosis/diagnosis_engine.dart';
import '../services/diagnosis/engine_selector.dart';
import '../services/storage/store_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_cta.dart';
import 'order_screen.dart';

/// نتيجة الفحص: بتشغّل المحرك على الصورة اللي اتاخدت فعلًا، وبتخزّن الفحص.
class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key, required this.imagePath, this.engine});

  final String imagePath;
  final DiagnosisEngine? engine;

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  late final DiagnosisEngine _engine = widget.engine ?? buildDiagnosisEngine();
  DiagnosisRecord? _record;
  String? _error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // بعد أول frame: مش مسموح setState أثناء البناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  Future<void> _run() async {
    setState(() {
      _error = null;
      _record = null;
    });
    try {
      final result = await _engine.analyze(imagePath: widget.imagePath);
      final record = DiagnosisRecord(
        diagnosis: result.diagnosis,
        imagePath: widget.imagePath,
        engineLabel: result.engineLabel,
        localOnly: result.localOnly,
        at: DateTime.now(),
      );
      if (!mounted) return;
      await StoreScope.of(context).addDiagnosis(record);
      if (!mounted) return;
      setState(() => _record = record);
    } on DiagnosisEngineException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'حصلت مشكلة في قراءة الصورة — جرّب تاني');
    }
  }

  Future<void> _addToMyPalms(DiagnosisRecord record) async {
    final store = StoreScope.of(context);
    final name = TextEditingController(text: 'نخلة ${store.palms.length + 1}');
    final variety = TextEditingController(text: 'برتمودا');
    final plot = TextEditingController(text: 'حوض 7');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('أضف النخلة لملفي', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم النخلة')),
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
    if (ok != true || !mounted) return;
    final palm = await store.addPalm(Palm(
      id: 'palm-${DateTime.now().millisecondsSinceEpoch}',
      name: name.text.trim().isEmpty ? 'نخلة' : name.text.trim(),
      variety: variety.text.trim(),
      plot: plot.text.trim(),
      createdAt: DateTime.now(),
    ));
    await store.addPalmEvent(
      palm.id,
      PalmEvent(
        title: 'فحص: ${record.diagnosis.diseaseName}',
        note: record.diagnosis.severity,
        at: record.at,
        kind: 'diagnosis',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('اتضافت ${palm.name} لملف نخيلك')));
  }

  @override
  Widget build(BuildContext context) {
    final record = _record;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                _Bar(engine: _engine, onRetry: _error == null ? null : _run),
                _Photo(path: widget.imagePath),
                if (_error != null)
                  _ErrorCard(message: _error!, onRetry: _run)
                else if (record == null)
                  const _LoadingCard()
                else ...[
                  _ResultCard(record: record),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => _addToMyPalms(record),
                        icon: const Icon(Icons.add, size: 18, color: AppColors.g700),
                        label: const Text('أضف النخلة لملفي',
                            style: TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.g700)),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.line, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 130),
              ],
            ),
            if (record?.diagnosis.product != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: PrimaryCta(
                  label: 'اطلب العلاج',
                  amountEgp: record!.diagnosis.product!.priceEgp,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => OrderScreen(record: record)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.engine, this.onRetry});

  final DiagnosisEngine engine;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.chevron_right),
          ),
          const Expanded(
            child: Text('نتيجة الفحص',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('جرّب تاني'))
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: engine.isLocalOnly ? AppColors.amberLight : AppColors.g100,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(engine.isLocalOnly ? 'محرك محلي' : 'API',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: engine.isLocalOnly ? const Color(0xFF8A5A0B) : AppColors.g700)),
            ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 150,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: AppColors.g100),
      clipBehavior: Clip.antiAlias,
      child: file.existsSync()
          ? Image.file(file, fit: BoxFit.cover, width: double.infinity)
          : const Center(child: Icon(Icons.image_not_supported_outlined, color: AppColors.muted)),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -26),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x2612211B), blurRadius: 36, offset: Offset(0, 16))],
        ),
        child: const Column(
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.6, color: AppColors.g600),
            ),
            SizedBox(height: 14),
            Text('بيفحص الصورة…', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text('المحرك المحلي بيقرا ألوان الصورة وبيختار أقرب حالة من قاعدة الحالات.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11.5, color: AppColors.muted, height: 1.7, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -26),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x2612211B), blurRadius: 36, offset: Offset(0, 16))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.error_outline, color: AppColors.red, size: 18),
                SizedBox(width: 8),
                Text('مش قادر أفحص الصورة',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 8),
            Text(message,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.muted, height: 1.7, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ElevatedButton(onPressed: onRetry, child: const Text('جرّب تاني')),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.record});

  final DiagnosisRecord record;

  @override
  Widget build(BuildContext context) {
    final d = record.diagnosis;
    final healthy = d.severity == 'سليمة';
    return Transform.translate(
      offset: const Offset(0, -26),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x2612211B), blurRadius: 36, offset: Offset(0, 16))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: healthy ? AppColors.g100 : AppColors.redLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(d.severity,
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: healthy ? AppColors.g700 : AppColors.red)),
                      ),
                      const SizedBox(height: 6),
                      Text(d.diseaseName,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      Text(d.diseaseNameLatin,
                          style: const TextStyle(
                              fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                _Ring(value: d.confidence),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF7EF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Color(0xFF8A5A0B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${record.engineLabel} — النتيجة مش تشخيص بيطري، والمهندس بيراجعها قبل العلاج.',
                      style: const TextStyle(
                          fontSize: 10.5,
                          height: 1.7,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B5636)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _BlockTitle('الأعراض اللي اتشافت في الصورة'),
            for (final s in d.symptoms) _Bullet(s),
            const SizedBox(height: 16),
            const _BlockTitle('خطة العلاج'),
            for (final step in d.plan) _Step(step: step),
            if (d.product != null) ...[
              const SizedBox(height: 14),
              _ProductRow(offer: d.product!),
            ],
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              backgroundColor: const Color(0xFFEDE7D8),
              valueColor: const AlwaysStoppedAnimation(AppColors.g500),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${(value * 100).round()}%',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const Text('ثقة',
                  style: TextStyle(fontSize: 8, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted)),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 7),
            decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12, height: 1.65, fontWeight: FontWeight.w600, color: Color(0xFF2A3A33))),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step});

  final TreatmentStep step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: AppColors.g100, borderRadius: BorderRadius.circular(8)),
            alignment: Alignment.center,
            child: Text('${step.order}',
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.g700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(step.text,
                style: const TextStyle(fontSize: 12, height: 1.6, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.offer});

  final ProductOffer offer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration:
                BoxDecoration(borderRadius: BorderRadius.circular(14), color: const Color(0xFFEAF3EC)),
            child: const Icon(Icons.science_outlined, color: AppColors.g700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                Text(offer.unit,
                    style: const TextStyle(
                        fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Text('${offer.priceEgp} ج.م',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
