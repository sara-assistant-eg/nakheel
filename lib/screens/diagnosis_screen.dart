import 'package:flutter/material.dart';

import '../models/diagnosis.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_cta.dart';
import 'order_screen.dart';

/// الشاشة 3 في design/03-diagnosis.png — أهم شاشة في التطبيق.
/// TODO: النتيجة دي بيانات ثابتة. المفروض تيجي من ApiClient.diagnose().
class DiagnosisScreen extends StatelessWidget {
  const DiagnosisScreen({super.key});

  static const _mock = Diagnosis(
    id: 'diag-1',
    palmId: 'palm-12',
    diseaseName: 'سوسة النخيل الحمراء',
    diseaseNameLatin: 'Rhynchophorus ferrugineus',
    severity: 'إصابة مبكرة',
    confidence: .91,
    confirmedByExpert: true,
    expertName: 'م. أحمد سيد',
    symptoms: [
      'نشارة خشب بنية عند قاعدة السعف',
      'اصفرار في السعف الأوسط وسيولة رائحة تخمّر',
      'ثقب دخول صغير في الجذع على ارتفاع متر',
    ],
    plan: [
      TreatmentStep(order: 1, text: 'اقطع السعف المصاب وحرقه بعيد عن الحوض — النهاردة'),
      TreatmentStep(order: 2, text: 'حقن الجذع بـ 50 مل محلول على 5 لتر ميه، مرة كل 15 يوم'),
      TreatmentStep(order: 3, text: 'علّق مصيدة فيرمون على مسافة 5 متر من النخلة'),
    ],
    product: ProductOffer(name: 'محلول حقن النخيل', unit: '1 لتر · يكفي 6 نخلات', priceEgp: 340),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                const _AppBar(),
                const _Photo(),
                // الكارت بيتداخل فوق الصورة 26 بكسل زي التصميم.
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: _ResultCard(
                    d: _mock,
                    onOrder: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OrderScreen()),
                    ),
                  ),
                ),
                const SizedBox(height: 130),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PrimaryCta(
                label: 'اطلب العلاج',
                amountEgp: _mock.product!.priceEgp,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OrderScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar();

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
          IconButton(onPressed: null, icon: const Icon(Icons.download_outlined)),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: AppColors.g100,
      ),
      alignment: Alignment.topLeft,
      padding: const EdgeInsets.all(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xD10B2B20),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Text('تم الفحص',
            style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.d, required this.onOrder});

  final Diagnosis d;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(color: Color(0x2612211B), blurRadius: 36, offset: Offset(0, 16)),
        ],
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
                    _Pill(text: d.severity, bg: AppColors.redLight, fg: AppColors.red),
                    const SizedBox(height: 6),
                    Text(d.diseaseName,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(d.diseaseNameLatin,
                        style: const TextStyle(
                            fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              _ConfidenceRing(value: d.confidence),
            ],
          ),
          const SizedBox(height: 14),
          if (d.confirmedByExpert) _Verified(name: d.expertName),
          const SizedBox(height: 16),
          const _BlockTitle('الأعراض اللي اتشافت في الصورة'),
          for (final s in d.symptoms) _Bullet(s),
          const SizedBox(height: 16),
          const _BlockTitle('خطة العلاج'),
          for (final step in d.plan) _Step(step: step),
          const SizedBox(height: 14),
          if (d.product != null) _ProductRow(offer: d.product!),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: fg)),
    );
  }
}

class _ConfidenceRing extends StatelessWidget {
  const _ConfidenceRing({required this.value});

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
              const Text('دقة',
                  style: TextStyle(
                      fontSize: 8, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Verified extends StatelessWidget {
  const _Verified({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDEDE2)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.g600,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Text('أح',
                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                const TextSpan(text: 'اتأكد منها '),
                TextSpan(
                    text: name,
                    style: const TextStyle(
                        color: AppColors.g700, fontWeight: FontWeight.w800)),
                const TextSpan(text: ' — مشتل البستان'),
              ]),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.5),
            ),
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
          style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted)),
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
            decoration: BoxDecoration(
                color: AppColors.amber, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12, height: 1.65, fontWeight: FontWeight.w600,
                    color: Color(0xFF2A3A33))),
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
            decoration: BoxDecoration(
                color: AppColors.g100, borderRadius: BorderRadius.circular(8)),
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
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFFEAF3EC),
            ),
            child: const Icon(Icons.science_outlined, color: AppColors.g700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.name,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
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
