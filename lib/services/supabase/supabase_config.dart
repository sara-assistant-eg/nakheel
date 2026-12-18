/// إعدادات Supabase — القيم بتتقرا وقت البناء:
///   flutter build apk --release --dart-define=NAKHEEL_SUPABASE_URL=... --dart-define=NAKHEEL_SUPABASE_ANON=...
///
/// الـ anon key مفتاح عام مقصود إنه يبقى جوه التطبيق: بيحدد المشروع بس،
/// والوصول للصفوف بيتحكم فيه بـ RLS على السيرفر. مفيش أي مفتاح سري هنا —
/// service_role عمره ما يتحط في تطبيق.
class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment(
    'NAKHEEL_SUPABASE_URL',
    defaultValue: 'https://vnmduicexhoyoeegdtzx.supabase.co',
  );

  static const anonKey = String.fromEnvironment(
    'NAKHEEL_SUPABASE_ANON',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZubWR1aWNleGhveW9lZWdkdHp4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc2MDM3NzksImV4cCI6MjExMzE3OTc3OX0.8XqEbhhsVCFFjzNnLtFCQktag8LC7_71yhWg8QFzRAg',
  );

  /// لو الاتنين فاضيين، التطبيق بيرجع للتخزين المحلي زي الأول.
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
