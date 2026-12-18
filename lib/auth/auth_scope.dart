import 'package:flutter/widgets.dart';

import '../services/auth/auth_repository.dart';

/// بيمرّر مستودع الحسابات لأي شاشة تحت. في الاختبارات بنحط واحد في الذاكرة.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.repository, required super.child});

  final AuthRepository repository;

  static AuthRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope مش موجود فوق الشجرة');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) => oldWidget.repository != repository;
}
