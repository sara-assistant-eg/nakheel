import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../models/order.dart';
import '../services/auth/auth_repository.dart';
import '../services/storage/nakheel_store.dart';
import '../services/update/apk_installer.dart';
import '../services/update/update_service.dart';
import '../services/update/apk_installer.dart';
import '../services/update/update_service.dart';
import '../services/storage/store_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import 'camera_screen.dart';
import 'orders_screen.dart';
import 'palm_file_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.account, required this.onSignOut});

  final Account account;
  final Future<void> Function() onSignOut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sand,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            _HomeTab(
              account: widget.account,
              onGoToTab: (i) => setState(() => _tab = i),
            ),
            const PalmFileScreen(embedded: true),
            const OrdersScreen(embedded: true),
            ProfileScreen(account: widget.account, onSignOut: widget.onSignOut),
          ],
        ),
      ),
      bottomNavigationBar: _Nav(current: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({required this.account, required this.onGoToTab});

  final Account account;
  final ValueChanged<int> onGoToTab;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  late final Future<AppUpdate?> _update = const UpdateService().check(AppConfig.appVersion);

  Account get account => widget.account;
  ValueChanged<int> get onGoToTab => widget.onGoToTab;

  Future<void> _requestVisit(BuildContext context) async {
    final store = StoreScope.of(context);
    final order = Order(
      id: newId('visit'),
      title: 'زيارة مهندس',
      lines: const [OrderLine(name: 'زيارة مهندس للفحص', qty: 1, price: AppConfig.visitFee)],
      total: AppConfig.visitFee,
      address: account.address.isEmpty ? 'أبو الريش قبلي — أسوان' : account.address,
      slot: 'في أقرب ميعاد',
      createdAt: DateTime.now(),
      kind: 'visit',
    );
    await store.addOrder(order);
    if (!context.mounted) return;
    onGoToTab(2);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('طلب الزيارة اتسجل في طلباتي')));
  }

  Future<void> _whatsapp(BuildContext context) async {
    final uri = Uri.parse('https://wa.me/${AppConfig.nurseryWhatsApp}');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش قادر أفتح واتساب. رقم المشتل: ${AppConfig.nurseryWhatsApp}')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش قادر أفتح واتساب. رقم المشتل: ${AppConfig.nurseryWhatsApp}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final last = store.lastDiagnosis;
    final palms = store.palms;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Header(account: account, palmsCount: palms.length),
        FutureBuilder<AppUpdate?>(
          future: _update,
          builder: (context, snap) {
            final update = snap.data;
            if (update == null) return const SizedBox.shrink();
            return _UpdateBanner(update: update);
          },
        ),
        FutureBuilder<AppUpdate?>(
          future: _update,
          builder: (context, snap) {
            final update = snap.data;
            if (update == null) return const SizedBox.shrink();
            return _UpdateBanner(update: update);
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _ScanCard(
            onScan: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CameraScreen()),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: _QuickTile(
                  title: 'كلّم المشرف',
                  subtitle: 'واتساب المشتل',
                  icon: Icons.chat_bubble_outline,
                  tint: const Color(0xFFFBE9C9),
                  iconColor: const Color(0xFFB4770F),
                  onTap: () => _whatsapp(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickTile(
                  title: 'اطلب زيارة',
                  subtitle: 'مهندس للحقل',
                  icon: Icons.local_shipping_outlined,
                  tint: AppColors.g100,
                  iconColor: AppColors.g700,
                  onTap: () => _requestVisit(context),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'آخر فحص', action: 'سجل الفحوصات'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: last == null
              ? _EmptyCard(
                  icon: Icons.camera_alt_outlined,
                  title: 'لسه مفيش فحص',
                  body: 'صوّر نخلة، والنتيجة هتتحفظ هنا وتبقى مرجع ليك.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CameraScreen()),
                  ),
                  action: 'ابدأ فحص',
                )
              : _LastCheckCard(
                  title: last.diagnosis.diseaseName,
                  subtitle: '${last.diagnosis.severity} · ${last.localOnly ? 'محرك محلي' : 'API'}',
                  when: '${last.at.day}/${last.at.month} — ${last.at.hour.toString().padLeft(2, '0')}:${last.at.minute.toString().padLeft(2, '0')}',
                  imagePath: last.imagePath,
                ),
        ),
        const SectionTitle(title: 'نخيلي', action: 'كل النخل'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: palms.isEmpty
              ? _EmptyCard(
                  icon: Icons.eco_outlined,
                  title: 'مفيش نخل مسجّل',
                  body: 'سجّل نخلة عشان سجل العلاج بتاعها يفضل معاك.',
                  onTap: () => onGoToTab(1),
                  action: 'افتح نخيلي',
                )
              : Row(
                  children: [
                    for (final p in palms.take(2)) ...[
                      Expanded(
                        child: _PalmChip(
                            title: p.name,
                            subtitle: '${p.variety} · ${p.plot}',
                            health: p.health / 100),
                      ),
                      if (p != palms.take(2).last) const SizedBox(width: 10),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 110),
      ],
    );
  }
}

class _UpdateBanner extends StatefulWidget {
  const _UpdateBanner({required this.update});

  final AppUpdate update;

  @override
  State<_UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<_UpdateBanner> {
  bool _busy = false;

  AppUpdate get update => widget.update;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEBCB92)),
      ),
      child: Row(
        children: [
          const Icon(Icons.system_update_alt, size: 20, color: Color(0xFF8A5A0B)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('فيه نسخة أحدث ${update.version}',
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF6B470A))),
                const Text('مش تحديث تلقائي — بتنزّل الـ APK وتنصّبه بنفسك',
                    style: TextStyle(
                        fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF8A6A2E))),
              ],
            ),
          ),
          StatefulBuilder(
            builder: (context, setLocal) {
              return TextButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setLocal(() => _busy = true);
                        var handled = false;
                        if (update.apkUrl != null) {
                          final path = await ApkInstaller.download(update.apkUrl!);
                          if (path != null) handled = await ApkInstaller.install(path);
                        }
                        if (!handled) {
                          handled = await launchUrl(Uri.parse(UpdateService.releasePage),
                              mode: LaunchMode.externalApplication);
                        }
                        setLocal(() => _busy = false);
                        if (!handled && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('افتح الرابط يدويًا: ${UpdateService.releasePage}')),
                          );
                        }
                      },
                child: Text(_busy ? 'بينزّل…' : 'نزّل',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF6B470A))),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UpdateBanner extends StatefulWidget {
  const _UpdateBanner({required this.update});

  final AppUpdate update;

  @override
  State<_UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<_UpdateBanner> {
  bool _busy = false;

  AppUpdate get update => widget.update;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEBCB92)),
      ),
      child: Row(
        children: [
          const Icon(Icons.system_update_alt, size: 20, color: Color(0xFF8A5A0B)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('فيه نسخة أحدث ${update.version}',
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF6B470A))),
                const Text('مش تحديث تلقائي — بتنزّل الـ APK وتنصّبه بنفسك',
                    style: TextStyle(
                        fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF8A6A2E))),
              ],
            ),
          ),
          StatefulBuilder(
            builder: (context, setLocal) {
              return TextButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setLocal(() => _busy = true);
                        var handled = false;
                        if (update.apkUrl != null) {
                          final path = await ApkInstaller.download(update.apkUrl!);
                          if (path != null) handled = await ApkInstaller.install(path);
                        }
                        if (!handled) {
                          handled = await launchUrl(Uri.parse(UpdateService.releasePage),
                              mode: LaunchMode.externalApplication);
                        }
                        setLocal(() => _busy = false);
                        if (!handled && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('افتح الرابط يدويًا: ${UpdateService.releasePage}')),
                          );
                        }
                      },
                child: Text(_busy ? 'بينزّل…' : 'نزّل',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF6B470A))),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.account, required this.palmsCount});

  final Account account;
  final int palmsCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('أهلاً بيك يا',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w600)),
              Text(account.name,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.2)),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration:
                    BoxDecoration(color: AppColors.g100, borderRadius: BorderRadius.circular(999)),
                child: Text(
                    account.address.isEmpty ? 'أسوان' : account.address,
                    style: const TextStyle(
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
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.g600, AppColors.g900]),
            ),
            alignment: Alignment.center,
            child: Text(account.name.isEmpty ? 'م' : account.name.characters.first,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
          ),
        ],
      ),
    );
  }
}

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
        boxShadow: const [BoxShadow(color: Color(0x660B2B20), blurRadius: 34, offset: Offset(0, 18))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('افحص نخلة',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 5),
          const Text('صوّر الجذع أو السعف، والنتيجة وخطة العلاج في أقل من دقيقة.',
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

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1EBDE)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppColors.g100, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 22, color: AppColors.g700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                Text(body,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted, height: 1.6, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(action,
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.g600)),
          ),
        ],
      ),
    );
  }
}

class _LastCheckCard extends StatelessWidget {
  const _LastCheckCard({
    required this.title,
    required this.subtitle,
    required this.when,
    required this.imagePath,
  });

  final String title;
  final String subtitle;
  final String when;
  final String imagePath;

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
            child: SizedBox(
              width: 60,
              height: 60,
              child: imagePath.isEmpty
                  ? Container(color: AppColors.g100)
                  : Image.file(File(imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                            color: AppColors.g100,
                            child: const Icon(Icons.image_outlined, color: AppColors.g600),
                          )),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                Text(when,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFFB6BFB8), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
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
              valueColor: AlwaysStoppedAnimation(health < .85 ? AppColors.amber : AppColors.g500),
            ),
          ),
        ],
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav({required this.current, required this.onTap});

  final int current;
  final ValueChanged<int> onTap;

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
                GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 74,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(items[i].$1,
                            size: 21,
                            color: i == current ? AppColors.g700 : const Color(0xFF9AA79F)),
                        const SizedBox(height: 4),
                        Text(items[i].$2,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: i == current ? AppColors.g700 : const Color(0xFF9AA79F),
                            )),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
