# WATHAQ — Current State

**تاريخ التحديث:** 2026-12-29

**حالة المشروع الحالية: تطبيق Flutter (APK) مع إعداد توقيع Release دائم.**

## التركيز الحالي

- **المسار الرئيسي:** تطبيق WATHAQ المبني بـ Flutter لنظام Android وإنتاج APK.
- **توقيع Android Release:** تم إعداد Workflow الإصدار لاستخدام مفتاح JKS دائم عبر أربعة GitHub Actions Repository secrets.
- **تشغيل الإصدار:** أصبح `.github/workflows/flutter-android-release.yml` يدوياً فقط عبر `workflow_dispatch`؛ أزيل مشغل push لتجنب البناء العرضي من الفرع القديم.
- **التحقق:** يتحقق Workflow من وجود أسرار التوقيع، ويفك keystore في مجلد Runner المؤقت، ويضبط Gradle على توقيع Release، ثم يرفض شهادة Android Debug قبل رفع APKs.
- **Workflow Debug:** بقي `.github/workflows/flutter-android.yml` دون تعديل.
- **أمان المفتاح:** ملف JKS وBase64 لا يدخلان المستودع؛ تحفظ النسخ الاحتياطية خارج GitHub Repository.
- **قاعدة البيانات:** أضيفت Migration جديدة لتسجيل تغييرات برامج الولاء والمكافآت، ومنع تفعيل البرامج للتجار غير النشطين، وإيقاف برامج التاجر تلقائياً عند تعليقه. ملف Migration ملتزم إلى `main` وطُبّق على Supabase الحي بتاريخ 2026-12-17.

## آخر إنجاز

- تطبيق Migration `20261216090000_loyalty_audit_and_merchant_suspension.sql` على Supabase بتاريخ 2026-12-17؛ أعاد SQL Editor النتيجة `Success. No rows returned`.
- إضافة قفل تحقق `FOR SHARE` لمنع تفعيل برنامج ولاء إذا لم يكن التاجر نشطاً.
- Triggers المضافة: `loyalty_programs_audit` على `loyalty_programs`، و`rewards_audit` على `rewards`، و`loyalty_programs_activation_guard` على `loyalty_programs`، و`merchants_auto_pause_loyalty_programs` على `merchants`.
- RPCs الإدارية: `admin_set_loyalty_program_state` و`admin_set_reward_active`؛ تستخدم `set_config('app.audit_source', 'rpc', true)` قبل UPDATE لتجنب ازدواج التسجيل.
- إعداد التوقيع الدائم لإصدارات Android Release وتوثيق إنشاء المفتاح والتحقق منه والنسخ الاحتياطي وإعداد Repository secrets.
- Phase 2 — Admin Cleanup: اكتملت بدمج PR #7، وتم التحقق منها في Production بتاريخ 2026-12-29.
- Phase 2 (Admin Cleanup) verified in Production on 2026-12-29.

### حالة التحقق

- [x] تطبيق Migration على Supabase بتاريخ 2026-12-17؛ SQL Editor: `Success. No rows returned`.
- [ ] سلوك auto-pause عند تعليق التاجر: **NOT YET TESTED**.
- [ ] التحقق من RLS وقراءة `audit_events`: **NOT YET VERIFIED**.

لم يتم تشغيل أي Workflow أو بناء APK ضمن تغيير Migration.

## الخطوة التالية

### البنية التشغيلية

- Vercel Production Branch: `main`؛ Root Directory: `platform-admin/`؛ النشر التلقائي من `main`.
- GitHub Pages: غير منشور منذ 2026-12-05.
- Android Release: Workflow يدوي عبر `workflow_dispatch` ويستخدم keystore دائم. الأسرار: `ANDROID_KEYSTORE_BASE64` و`ANDROID_KEYSTORE_PASSWORD` و`ANDROID_KEY_ALIAS` و`ANDROID_KEY_PASSWORD`.

### إعادة تنظيم مسؤوليات المنصة ومراحل العمل

- Admin: الإشراف فقط — اعتماد التجار، الاشتراكات، المستخدمون، وسجل التدقيق.
- Merchant: العمليات اليومية — برامج الولاء، المكافآت، الموظفون، وQR.
- Phase 1 — Audit Triggers: Migration مطبقة؛ اختبارات auto-pause وRLS/audit_events ما زالت معلقة.
- Phase 2 — Admin Cleanup: **COMPLETE**.
- Phase 3 — Merchant Programs/Rewards UI: **NEXT**.
- Phase 4 — QR RPCs.
- Phase 5 — QR UI.
- Phase 6 — APK + Testing.

المرحلة التالية هي Phase 3 — Merchant Programs/Rewards UI.
