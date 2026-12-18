
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/platform/file_bytes.dart';
import '../theme/app_theme.dart';
import 'diagnosis_screen.dart';

/// شاشة التصوير. بتفتح كاميرا الموبايل الحقيقية عن طريق image_picker،
/// وبتستخدم المعرض كبديل. مفيش نتيجة بتطلع من غير صورة.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, this.picker});

  final ImagePicker? picker;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late final ImagePicker _picker = widget.picker ?? ImagePicker();
  bool _busy = false;
  String? _error;

  Future<void> _capture(ImageSource source) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final shot = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (!mounted) return;
      if (shot == null) {
        setState(() => _busy = false);
        return;
      }
      final probe = await readBytesAt(shot.path);
      if (probe == null || probe.isEmpty) {
        setState(() {
          _busy = false;
          _error = 'الصورة اتاخدت بس مش مقروءة — جرّب تاني';
        });
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DiagnosisScreen(imagePath: shot.path)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = source == ImageSource.camera
            ? 'مش قادر أفتح الكاميرا. اتأكد إن صلاحية الكاميرا مفتوحة للتطبيق، أو استخدم المعرض.'
            : 'مش قادر أفتح المعرض على الجهاز ده.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A241B),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _GlassButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Text('فحص نخلة',
                      style: TextStyle(
                          color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 40),
                ],
              ),
              const Spacer(),
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Colors.white.withOpacity(.22), width: 1.6),
                  color: Colors.white.withOpacity(.04),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.center_focus_strong_outlined, size: 54, color: Color(0xFFB9F0CE)),
                    SizedBox(height: 12),
                    Text('صوّر الجذع أو السعف',
                        style: TextStyle(
                            color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'الكاميرا هتفتح على الموبايل. قرّب من مكان النشارة أو السعف الأصفر، وخلّي الضوء على النهار.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color(0xFFCFE3D8), fontSize: 12.5, height: 1.9, fontWeight: FontWeight.w600),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A1D17),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF6B3A2E)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, size: 16, color: Color(0xFFF0B0A0)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!,
                            style: const TextStyle(
                                color: Color(0xFFF0C4B8),
                                fontSize: 11.5,
                                height: 1.7,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GlassButton(
                    icon: Icons.photo_library_outlined,
                    onTap: _busy ? null : () => _capture(ImageSource.gallery),
                    size: 52,
                  ),
                  const SizedBox(width: 30),
                  GestureDetector(
                    onTap: _busy ? null : () => _capture(ImageSource.camera),
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(color: Colors.white.withOpacity(.25), spreadRadius: 6),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: _busy
                          ? const SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.6, color: AppColors.g800))
                          : Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF0B2B20), width: 2),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 30),
                  _GlassButton(
                    icon: Icons.mic_none_rounded,
                    onTap: _busy
                        ? null
                        : () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('الوصف بالصوت مش مبني في النسخة دي — التصوير شغّال.'),
                              ),
                            ),
                    size: 52,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'لو الكاميرا مش متاحة، استخدم زر المعرض على الشمال.',
                style: TextStyle(color: Color(0xFF8FB0A0), fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, this.onTap, this.size = 40});

  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.14),
          borderRadius: BorderRadius.circular(size * 0.35),
          border: Border.all(color: Colors.white.withOpacity(.2)),
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.44),
      ),
    );
  }
}
