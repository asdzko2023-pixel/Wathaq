# WATHAQ — Decision Log

سجل القرارات الاستراتيجية وأسبابها.

## 2026-12-29

### القرار: اعتماد OAuth redirect ديناميكي

OAuth redirect uses `window.location.origin + pathname` (dynamic). Works on both Production and Preview without per-environment config.

## 2026-12-17

### القرار: اعتماد استراتيجية Audit Triggers مع context flag
اعتماد Audit Triggers لتغييرات `loyalty_programs` و`rewards`، مع إبقاء التسجيل التفصيلي داخل RPCs الإدارية واستخدام `set_config('app.audit_source', 'rpc', true)` لتجنب إدخالات Audit المكررة. يسجل Trigger A/B التغييرات المباشرة، ويسجل Trigger A تغييرات auto-pause عند تعليق التاجر. لا تتم إعادة تفعيل البرامج تلقائياً عند استئناف التاجر. طُبقت Migration على Supabase بتاريخ 2026-12-17، وأعاد SQL Editor `Success. No rows returned`. لم يُختبر auto-pause بعد، كما لم يتم التحقق من RLS أو سجلات `audit_events`.

### القرار: فصل مسؤوليات الإدارة والتاجر وترتيب مراحل التنفيذ
الإدارة (Admin) للإشراف فقط: اعتماد التجار، الاشتراكات، المستخدمون، وسجل التدقيق. التاجر (Merchant) للعمليات اليومية: برامج الولاء، المكافآت، الموظفون، وQR. ترتيب التنفيذ: Phase 1 Audit Triggers (Migration مطبقة؛ auto-pause وRLS/audit_events pending)؛ Phase 2 Admin Cleanup (إزالة وظائف التاجر الثماني من `platform-admin/app.js`)؛ Phase 3 Merchant Programs/Rewards UI؛ Phase 4 QR RPCs؛ Phase 5 QR UI؛ Phase 6 APK + Testing. لا يبدأ Phase 2 قبل إغلاق التحقق المطلوب للمرحلة الأولى.

## 2026-12-13

### القرار: إصلاح بنية HTML لقسم نظام الولاء
Rebuilt loyalty section HTML structure; no null checks needed.

## 2026-12-08

### القرار: اعتماد توقيع Android Release الدائم
اعتماد ملف JKS دائم باسم `wathaq-release.jks` وAlias باسم `wathaq-release` لتوقيع إصدارات Android Release. تُمرر بيانات المفتاح إلى GitHub Actions عبر Repository secrets الأربعة: `ANDROID_KEYSTORE_BASE64` و`ANDROID_KEYSTORE_PASSWORD` و`ANDROID_KEY_ALIAS` و`ANDROID_KEY_PASSWORD`. يُشغّل Workflow الإصدار يدوياً فقط عبر `workflow_dispatch` لتجنب البناءات العرضية. يتحقق Workflow من وجود الأسرار ويفك المفتاح في مساحة Runner المؤقتة ويضبط Gradle لتوقيع Release ويرفض شهادة Android Debug. يبقى Workflow الخاص بـ Debug مستقلاً دون تغيير. لا يُشغّل البناء أو يُوزع APK إلا بعد تشغيل يدوي ومراجعة النتيجة.

## 2026-12-04

### القرار: احتساب مستوى عضوية وثاق من النقاط المكتسبة مدى الحياة
اعتماد خمسة مستويات: عضو وثاق (0–50)، عضو وثاق فضي (51–200)، عضو وثاق ذهبي (201–700)، عضو وثاق بلاتيني (701–2000)، وعضو وثاق ماسي (2001 فأكثر). يعتمد المستوى على مجموع `lifetime_points` عبر حسابات العميل، لا على الرصيد القابل للاستبدال `points_balance`.

### القرار: سلوك أزرار الإشعارات والمكافآت والمفضلة
اعتماد رسالة واضحة عند ضغط جرس الإشعارات لعدم وجود شاشة إشعارات مستقلة حالياً، وربط «عرض الكل» في قسم المكافآت بتبويب المكافآت. تُدار المفضلة عبر عمليتي Supabase `insert` و`delete` بدلاً من `upsert`، اتساقاً مع صلاحيات الجدول الحالية التي تسمح بالإضافة والحذف دون التحديث.

### القرار: التوافق الخلفي لمعامل lifetimePoints في HomeDashboard
اعتماد القيمة الافتراضية `0` لمعامل `lifetimePoints` بدلاً من إلزام جميع مواضع إنشاء `HomeDashboard` بتمريره. يضمن ذلك توافق الإنشاءات القديمة، بينما يواصل مسار `HomeRepository` تمرير مجموع النقاط المكتسبة مدى الحياة الفعلي من قاعدة البيانات.

### القرار: عزل تطبيق الويب والتركيز على تطبيق Flutter
نقل مصدر PWA من `web/` إلى `archive/web/` مع الاحتفاظ بجميع ملفاته، وتحويل التركيز الحالي إلى تطبيق Flutter وإنتاج APK. لا يعني هذا حذف واجهات الإدارة والتاجر المستضافة على Vercel.

## 2026-12-03

### القرار: إكمال مسار A ونشر web/ بدلًا من أرشفته
اعتماد `web/` كمصدر واجهة الويب النشط، وإكمال إصلاحه ونشره إلى GitHub Pages بدل اعتباره مساراً أرشيفياً.

### القرار: استخدام PR والفحوصات قبل الدمج
اعتماد Pull Request ومراجعة التغييرات ونتائج Checks قبل دمج التعديلات، لتقليل مخاطر إدخال تغييرات غير متحققة إلى `main`.

### القرار: عدم تعديل RLS حالياً
عدم إجراء تعديلات على سياسات RLS في هذه المرحلة، بناءً على نتيجة المراجعة الحالية التي أكدت سلامتها؛ يؤجل أي تعديل عليها إلى مهمة مستقلة عند ظهور حاجة مثبتة.
