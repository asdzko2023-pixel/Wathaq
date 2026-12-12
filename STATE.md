# WATHAQ — Current State

**تاريخ التحديث:** 2026-12-08

**حالة المشروع الحالية: تطبيق Flutter (APK) مع إعداد توقيع Release دائم؛ لم يُنفّذ بناء بعد هذا التعديل.**

## التركيز الحالي

- **المسار الرئيسي:** تطبيق WATHAQ المبني بـ Flutter لنظام Android وإنتاج APK.
- **توقيع Android Release:** تم إعداد Workflow الإصدار لاستخدام مفتاح JKS دائم عبر أربعة GitHub Actions Repository secrets.
- **تشغيل الإصدار:** أصبح `.github/workflows/flutter-android-release.yml` يدوياً فقط عبر `workflow_dispatch`؛ أزيل مشغل push لتجنب البناء العرضي من الفرع القديم.
- **التحقق:** يتحقق Workflow من وجود أسرار التوقيع، ويفك keystore في مجلد Runner المؤقت، ويضبط Gradle على توقيع Release، ثم يرفض شهادة Android Debug قبل رفع APKs.
- **Workflow Debug:** بقي `.github/workflows/flutter-android.yml` دون تعديل.
- **أمان المفتاح:** ملف JKS وBase64 لا يدخلان المستودع؛ تحفظ النسخ الاحتياطية خارج GitHub Repository.

## آخر إنجاز

P0 #001 (renderLoyalty) resolved.

إضافة إعداد التوقيع الدائم إلى Workflow إصدار Android، وتوثيق إنشاء المفتاح والتحقق منه والنسخ الاحتياطي وإعداد Repository secrets واستخدام Codespaces الاختياري.

تم تحديث README وسجل التغييرات والقرارات. لم يتم تشغيل Workflow أو بناء APK أو نشر إصدار ضمن هذا التغيير.

## الخطوة التالية

تشغيل `WATHAQ Android Release (3 APKs)` يدوياً من GitHub Actions عبر `workflow_dispatch`، ثم مراجعة نتيجة البناء والتوقيع قبل توزيع APK.
