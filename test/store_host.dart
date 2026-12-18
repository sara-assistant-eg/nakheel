import 'package:flutter/widgets.dart';
import 'package:nakheel/services/storage/nakheel_store.dart';
import 'package:nakheel/services/storage/store_scope.dart';

/// غلاف بسيط للاختبارات: بيحط المخزن فوق الشجرة.
class NakheelStoreHost extends StatelessWidget {
  const NakheelStoreHost({super.key, required this.store, required this.child});

  final NakheelStore store;
  final Widget child;

  @override
  Widget build(BuildContext context) => StoreScope(store: store, child: child);
}
