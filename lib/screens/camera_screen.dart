import 'package:flutter/material.dart';

import 'diagnosis_screen.dart';

/// الشاشة 2 في design/02-camera.png
/// TODO: image_picker + إطار توجيه + رفع الصورة. الكاميرا الحقيقية لسه مش متوصلة.
class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // TODO: CameraPreview بدل الخلفية
          Container(color: const Color(0xFF12301F)),
          const _TopBar(),
          const Center(child: _Reticle()),
          const Positioned(
            left: 0,
            right: 0,
            top: 430,
            child: Column(
              children: [
                Text('خلّي الجذع في النص',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
                SizedBox(height: 5),
                Text('قرّب من مكان النشارة أو السعف الأصفر',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFD9EDE2), fontSize: 11.5)),
              ],
            ),
          ),
          Positioned(
            bottom: 34,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _SideButton(icon: Icons.photo_library_outlined),
                const SizedBox(width: 34),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DiagnosisScreen()),
                  ),
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.white.withValues(alpha: .28), spreadRadius: 5),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF0B2B20), width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 34),
                const _SideButton(icon: Icons.mic_none_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _GlassButton(icon: Icons.close_rounded),
            const Text('فحص نخلة',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
            const _GlassButton(icon: Icons.bolt_outlined),
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

/// إطار التوجيه — أربع زوايا.
class _Reticle extends StatelessWidget {
  const _Reticle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: CustomPaint(painter: _ReticlePainter()),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .95)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const arm = 44.0;
    // TODO: تحريك الإطار حسب اكتشاف حدود النخلة
    for (final corner in [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ]) {
      final dx = corner.dx == 0 ? 1 : -1;
      final dy = corner.dy == 0 ? 1 : -1;
      canvas.drawLine(corner, corner.translate(arm * dx, 0), p);
      canvas.drawLine(corner, corner.translate(0, arm * dy), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
