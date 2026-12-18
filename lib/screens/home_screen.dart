import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import 'camera_screen.dart';

/// الشاشة 1 في design/01-home.png
/// أول فتح: زرار كاميرا واحد، مفيش تسجيل، مفيش قراءة مطلوبة.
/// TODO: ربط "آخر فحص" و"نخيلي" بالـ API — لسه بيانات ثابتة.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const _Header(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ScanCard(
                onScan: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CameraScreen()),
                ),
              ),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: _QuickRow()),
            const SectionTitle(title: 'آخر فحص', action: 'كل الفحوصات'),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: _LastCheckCard()),
            const SectionTitle(title: 'نخيلي', action: '18 نخلة'),
            const _PalmsRow(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomNav(currentIndex: 0),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('أهلاً بيك يا',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w600)),
              const Text('محمد عبد الله',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.2)),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.g100,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text('أبو الريش قبلي · أسوان',
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.g700, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.g600, AppColors.g900]),
            ),
            alignment: Alignment.center,
            child: const Text('م',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
          ),
        ],
      ),
    );
  }
}

/// كارت الفحص — الخلفية فيها صورة سعف النخيل المخفّفة.
class _ScanCard extends StatelessWidget {
  const _ScanCard({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF17553F), AppColors.g900],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x660B2B20), blurRadius: 34, offset: Offset(0, 18)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('افحص نخلة',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 5),
          const Text('صوّر الجذع أو السعف، والنتيجة وخطة العلاج في 30 ثانية.',
              style: TextStyle(fontSize: 12, height: 1.7, color: Color(0xFFCFE3D8))),
          const SizedBox(height: 13),
          SizedBox(
            height: 50,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: onScan,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_camera_outlined, size: 19, color: AppColors.g800),
                    SizedBox(width: 8),
                    Text('افتح الكاميرا',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.g900)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _QuickTile(
            title: 'كلّم المشرف',
            subtitle: 'صوت أو رسالة',
            icon: Icons.mic_none_rounded,
            tint: Color(0xFFFBE9C9),
            iconColor: Color(0xFFB4770F),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _QuickTile(
            title: 'اطلب زيارة',
            subtitle: 'مهندس للحقل',
            icon: Icons.local_shipping_outlined,
            tint: AppColors.g100,
            iconColor: AppColors.g700,
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EADC)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

/// TODO: بيانات ثابتة للعرض فقط — المفروض تيجي من /diagnoses/latest.
class _LastCheckCard extends StatelessWidget {
  const _LastCheckCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: 60,
              height: 60,
              color: AppColors.g100,
              child: const Icon(Icons.eco_outlined, color: AppColors.g600),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('نخلة 12 · برتمودا',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                SizedBox(height: 2),
                Text('سوسة النخيل الحمراء — إصابة مبكرة',
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.chevron_left, color: Color(0xFF9AA79F)),
        ],
      ),
    );
  }
}

class _PalmsRow extends StatelessWidget {
  const _PalmsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: const [
          Expanded(child: _PalmChip(title: 'حوض 7', subtitle: '12 نخلة · برتمودا', health: .78)),
          SizedBox(width: 10),
          Expanded(child: _PalmChip(title: 'حوض 3', subtitle: '6 نخلة · سكوتي', health: .94)),
        ],
      ),
    );
  }
}

class _PalmChip extends StatelessWidget {
  const _PalmChip({required this.title, required this.subtitle, required this.health});

  final String title;
  final String subtitle;
  final double health;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              Text('${(health * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.muted, fontWeight: FontWeight.w600)),
            ],
          ),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: health,
              minHeight: 5,
              backgroundColor: const Color(0xFFEFE9DA),
              valueColor: AlwaysStoppedAnimation(
                  health < .85 ? AppColors.amber : AppColors.g500),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'الرئيسية'),
      (Icons.eco_outlined, 'نخيلي'),
      (Icons.shopping_bag_outlined, 'طلباتي'),
      (Icons.person_outline, 'حسابي'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEFE8DA))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < items.length; i++)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(items[i].$1,
                        size: 21,
                        color: i == currentIndex ? AppColors.g700 : const Color(0xFF9AA79F)),
                    const SizedBox(height: 4),
                    Text(items[i].$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: i == currentIndex ? AppColors.g700 : const Color(0xFF9AA79F),
                        )),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
