# WATHAQ — Current State

**تاريخ التحديث:** 2026-12-17

**حالة المشروع الحالية: تطبيق Flutter (APK) مع إعداد توقيع Release دائم.**

## التركيز الحالي

- **المسار الرئيسي:** تطبيق WATHAQ المبني بـ Flutter لنظام Android وإنتاج APK.
- **توقيع Android Release:** تم إعداد Workflow الإصدار لاستخدام مفتاح JKS دائم عبر أربعة GitHub Actions Repository secrets.
- **تشغيل الإصدار:** أصبح `.github/workflows/flutter-android-release.yml` يدوياً فقط عبر `workflow_dispatch`؛ أزيل مشغل push لتجنب البناء العرضي من الفرع القديم.
- **التحقق:** يتحقق Workflow من وجود أسرار التوقيع، ويفك keystore في مجلد Runner المؤقت، ويضبط Gradle على توقيع Release، ثم يرفض شهادة Android Debug قبل رفع APKs.
- **Workflow Debug:** بقي `.github/workflows/flutter-android.yml` دون تعديل.
- **أمان المفتاح:** ملف JKS وBase64 لا يدخلان المستودع؛ تحفظ النسخ الاحتياطية خارج GitHub Repository.
- **قاعدة البيانات:** أضيفت Migration جديدة لتسجيل تغييرات برامج الولاء والمكافآت، ومنع تفعيل البرامج للتجار غير النشطين، وإيقاف برامج التاجر تلقائياً عند تعليقه. ملف Migration ملتزم إلى `main`؛ **لم تُطبّق بعد على Supabase الحي وتنتظر التطبيق اليدوي**.

## آخر إنجاز

- إضافة Migration `20261216090000_loyalty_audit_and_merchant_suspension.sql` إلى المستودع، مع Audit Triggers وauto-pause عند تعليق التاجر.
- إضافة قفل تحقق `FOR SHARE` لمنع تفعيل برنامج ولاء إذا لم يكن التاجر نشطاً.
- اعتماد `app.audit_source` كـ context flag لمنع ازدواج التسجيل بين Audit Triggers وRPCs الإدارية.
- إعداد التوقيع الدائم لإصدارات Android Release وتوثيق إنشاء المفتاح والتحقق منه والنسخ الاحتياطي وإعداد Repository secrets.

لم يتم تطبيق Migration على Supabase الحي، ولم يتم تشغيل أي Workflow أو بناء APK ضمن هذا التغيير.

## الخطوة التالية

تطبيق Migration يدوياً عبر Supabase Dashboard → SQL Editor بعد مراجعتها، ثم متابعة خطة التحقق. تشغيل Workflow إصدار Android يبقى إجراءً يدوياً مستقلاً.
