# نخيل — قاعدة البيانات (Supabase)

المشروع: `nakheel` · ref: `vnmduicexhoyoeegdtzx` · المنطقة: eu-west-1 · على حساب sara-assistant-eg.

- URL: `https://vnmduicexhoyoeegdtzx.supabase.co`
- الـ anon key جوه التطبيق (`lib/services/supabase/supabase_config.dart`). ده مفتاح عام مقصود: بيحدد المشروع بس، والحماية الحقيقية في RLS.
- الـ service_role key **مش** في التطبيق ولا في الريبو. بيتقرا من لوحة Supabase وقت الحاجة بس.
- باسورد قاعدة البيانات محفوظ في الـ Vault باسم «Supabase (nakheel DB)».

## الجداول

| جدول | مين بيملك الصف | الأعمدة المهمة |
|---|---|---|
| `profiles` | `id = auth.uid()` | name, phone, job, address |
| `palms` | `user_id` | name, variety, plot, health, local_id |
| `orders` | `user_id` | title, total, address, slot, status, kind, lines (jsonb), local_id |
| `diagnoses` | `user_id` | disease_name, severity, confidence, engine_label, local_only, image_path, plan (jsonb), local_id |

`local_id` هو المعرّف اللي بيولّده التطبيق على الجهاز، ومعه فهرس فريد `(user_id, local_id)` عشان المزامنة تبقى idempotent.

## RLS

RLS مفعّل على الأربع جداول، وكل جدول عليه سياسات منفصلة لـ select/insert/update/delete، كلها `auth.uid() = user_id` (أو `= id` في profiles). البروفايل بيتعمل تلقائيًا بـ trigger على `auth.users`.

### إزاي اتختبر فعليًا

بمستخدمين حقيقيين على المشروع، عن طريق Auth API و PostgREST بنفس الطريقة اللي التطبيق بيكلم بيها السيرفر:

1. إنشاء حسابين: `nakheel.rls.a@example.com` و `nakheel.rls.b@example.com` (بـ admin API، إيميل مؤكد).
2. تسجيل دخول الاتنين بكلمة السر، وأخد JWT لكل واحد.
3. الحساب أ كتب صف في `palms` و`orders` و`diagnoses` → كلها `201`.
4. أ قرأ جداوله → صف واحد في كل جدول.
5. ب قرأ نفس الجداول → **صفر صفوف** في التلاتة.
6. ب قرأ صف أ بالـ id → `[]`، وبروفايل أ → `[]`.
7. ب حاول يكتب صف باسم أ → `403` و`42501: new row violates row-level security policy for table "palms"`.
8. ب كتب صف لنفسه → `201`، وشافه هو بس.
9. من غير تسجيل دخول (anon) → `401` و`42501: permission denied`.

## تشغيل الـ SQL

```bash
# بالاتصال المباشر (pooler، session mode)
psql "postgresql://postgres.vnmduicexhoyoeegdtzx:<db-password>@aws-1-eu-west-1.pooler.supabase.com:5432/postgres" \
  -f supabase/schema.sql -f supabase/sync_columns.sql
```

أو من SQL Editor في لوحة Supabase: الصق محتوى `schema.sql` ثم `sync_columns.sql`.

## حسابات الاختبار

`nakheel.rls.a@example.com` و `nakheel.rls.b@example.com` — اتعملوا للاختبار بس وممكن يتحذفوا من Authentication → Users في أي وقت.

## اللي لسه ناقص

- القراءة لسه من الجهاز: المزامنة في اتجاه واحد (جهاز → سيرفر). السحب من السيرفر عند تسجيل الدخول على جهاز تاني مش متعمل.
- مفيش استرجاع باسورد من داخل التطبيق (Supabase بيبعته بالإيميل لو اتفعّل).
- تأكيد الإيميل متقفّل على المشروع (`mailer_autoconfirm = true`) عشان التسجيل يبقى فوري زي ما التطبيق متصمم.
