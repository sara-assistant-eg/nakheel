import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

/// نقطة البداية.
/// ملاحظة: ده هيكل مبدئي — مفيش منطق تشغيل ولا اتصال بأي خدمة لسه.
void main() {
  runApp(const NakheelApp());
}

class NakheelApp extends StatelessWidget {
  const NakheelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نخيل',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // التطبيق عربي بالكامل من أول يوم: RTL + تنسيق عربي
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomeScreen(),
    );
  }
}
