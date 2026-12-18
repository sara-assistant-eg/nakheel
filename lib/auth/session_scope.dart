import 'package:flutter/widgets.dart';

import '../services/auth/auth_repository.dart';

/// الحساب الحالي متاح لأي شاشة (العنوان الافتراضي للتوصيل مثلًا).
class SessionScope extends InheritedWidget {
  const SessionScope({super.key, required this.account, required super.child});

  final Account account;

  static Account? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()?.account;

  static Account of(BuildContext context) {
    final a = maybeOf(context);
    assert(a != null, 'SessionScope مش موجود فوق الشجرة');
    return a!;
  }

  @override
  bool updateShouldNotify(SessionScope oldWidget) => oldWidget.account != account;
}
