# WATHAQ — Changelog

## 2026-12-04

- احتساب مستويات عضوية وثاق الخمسة من مجموع `lifetime_points` في حسابات العميل.
- تحديث التخزين المحلي للوحة الرئيسية إلى `wathaq.home.v2` وتوصيل `PointsCard` ببيانات المستوى والتقدم المحسوبة.
- جعل معامل `HomeDashboard.lifetimePoints` اختيارياً بقيمة افتراضية `0` لضمان التوافق الخلفي مع مواضع الإنشاء القديمة وإصلاح خطأ `missing_required_argument` في تحليل Flutter.

سجل تراكمي لأهم التغييرات والإنجازات.

## 2026-12-03

- إصلاح `merchantData()` في `web/app.js` لاستكمال تحميل بيانات التاجر.
- إضافة/استكمال `merchantActivityMarkup()` في `web/app.js` لعرض نشاط التاجر.
- تحديث إعدادات سير العمل `.github/workflows/ci-deploy.yml`.
- دمج PR #6 بعد مراجعة التغييرات واجتياز الفحوصات (Checks).
- تنفيذ نشر يدوي لواجهة الويب إلى GitHub Pages بنجاح عبر Run #116.
- إضافة ملفات خرائط المشروع إلى جذر المستودع:
  - `PROJECT_MAP.md`
  - `LIVE_URLS.md`
  - `DEAD_FILES.md`
