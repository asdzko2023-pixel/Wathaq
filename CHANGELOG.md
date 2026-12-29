# WATHAQ — Changelog

## 2026-12-29

### Phase 2 — Admin Cleanup completed and verified

- Merged PR #7: removed 8 merchant-operation UIs from Admin.
- Updated CI checks by removing 6 obsolete greps.
- Made the OAuth redirect dynamic using `window.location.origin + window.location.pathname`.
- Verified the Phase 2 changes in Production.

## 2026-12-17

### Phase 1 — Audit Triggers applied

- Applied `supabase/migrations/20261216090000_loyalty_audit_and_merchant_suspension.sql` to Supabase on 2026-12-17; SQL Editor returned `Success. No rows returned`.
- Added triggers: `loyalty_programs_audit`, `rewards_audit`, `loyalty_programs_activation_guard`, and `merchants_auto_pause_loyalty_programs`.
- Admin RPCs: `admin_set_loyalty_program_state` and `admin_set_reward_active`; both set `app.audit_source` to `rpc` before UPDATE to prevent duplicate audit entries.
- Auto-pause behavior: NOT YET TESTED. RLS / `audit_events` verification: NOT YET VERIFIED.

## 2026-12-13

- Fix null exception in admin loyalty section.

## 2026-12-08

- اعتماد توقيع Android Release الدائم عبر JKS وأسرار GitHub Actions Repository الأربعة؛ أصبح Workflow الإصدار يدوياً فقط عبر `workflow_dispatch`. أضيف التحقق من عدم استخدام شهادة Android Debug وتوثيق إنشاء المفتاح والنسخ الاحتياطي وCodespaces. لم يُشغّل البناء ولم يُنتج APK ضمن هذا التغيير.

## 2026-12-04

- احتساب مستويات عضوية وثاق الخمسة من مجموع `lifetime_points` في حسابات العميل.
- تحديث التخزين المحلي للوحة الرئيسية إلى `wathaq.home.v2` وتوصيل `PointsCard` ببيانات المستوى والتقدم المحسوبة.
- جعل معامل `HomeDashboard.lifetimePoints` اختيارياً بقيمة افتراضية `0` لضمان التوافق الخلفي مع مواضع الإنشاء القديمة وإصلاح خطأ `missing_required_argument` في تحليل Flutter.
- 2026-12-04: نجاح بناء APK وتثبيته، تأكيد عمل مستويات العضوية الخمسة.
- إصلاح زر الإشعارات برسالة توضح عدم وجود إشعارات حالياً.
- ربط زر «عرض الكل» في قسم المكافآت بتبويب المكافآت.
- إصلاح المفضلة باستخدام `insert` للإضافة و`delete` للإزالة، مع معالجة الجلسة والأخطاء وإعادة تحميل المتاجر.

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
