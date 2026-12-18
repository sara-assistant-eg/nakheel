import 'package:flutter/widgets.dart';

import 'nakheel_store.dart';

/// بيوصّل البيانات لأي شاشة، وبيعيد بناء اللي بيتغير.
class StoreScope extends InheritedNotifier<NakheelStore> {
  const StoreScope({super.key, required NakheelStore store, required super.child})
      : super(notifier: store);

  static NakheelStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope مش موجود فوق الشجرة');
    return scope!.notifier!;
  }
}
