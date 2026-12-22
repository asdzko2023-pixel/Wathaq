# WATHAQ — Project Map

> مرجع بنية المشروع على فرع `main`. يوضح الجدول وظيفة المسارات وحالتها، ولا يعني وصف `Live` أن كل مسار تم اختباره إنتاجيًا.

| المسار | النوع | الحالة | الغرض |
|---|---|---|---|
| `platform-admin/` | واجهة ويب للإدارة والتاجر | Live | Admin للإشراف (اعتماد التجار والاشتراكات والمستخدمون والتدقيق)، وMerchant للعمليات اليومية (برامج الولاء والمكافآت والموظفون وQR)؛ تشمل `index.html` و`merchant.html` وملفات JavaScript وCSS |
| `web/` | مصدر واجهة الويب وPWA | Archive | نُقل إلى `archive/web/` للحفاظ عليه؛ لم يعد ضمن مسار التطوير النشط، والتركيز الحالي على تطبيق Flutter |
| `archive/` | مجلد أرشيف | Archive | يحتفظ بالمسارات المعزولة من التطوير النشط، ومنها مصدر PWA السابق `archive/web/` |
| `public/` | مخرجات بناء ونشر | Archive | مخرجات بناء ويب تاريخية؛ ليست مصدر التطوير الأساسي |
| `lib/` | تطبيق Flutter | Flutter | تطبيق Android قيد التطوير وغير منشور حاليًا وفق الحالة المعتمدة |
| `app/` | أدوات بناء | Live | يحتوي `build.mjs` الذي يبني `public/` من `web/`؛ ليس مجلدًا ميتًا |
| `supabase/` | قاعدة البيانات والخدمات الخلفية | Live | ملفات Bootstrap وEdge Functions وMigrations وSeed وTests الخاصة بـ WATHAQ-CORE |
| `reference/` | مصدر تاريخي مرجعي | Archive | يحتفظ بمصدر v0.6 القديم وهجراته واختباراته؛ خارج مسار البناء النشط |
| `WATHAQ_SOURCE_v0.1.zip` | أرشيف ZIP | Archive | نسخة مصدر تاريخية |
| `WATHAQ_SOURCE_v0.2.zip` | أرشيف ZIP | Archive | نسخة مصدر تاريخية |
| `WATHAQ_SOURCE_v0.3.zip` | أرشيف ZIP | Archive | نسخة مصدر تاريخية |
| `WATHAQ_SOURCE_v0.5.zip` | أرشيف ZIP | Archive | نسخة مصدر تاريخية |
| `WATHAQ_SOURCE_v0.6.zip` | أرشيف ZIP | Archive | مرجع تاريخي لا يستخدمه مسار البناء الحالي |
| `.github/` | إعدادات GitHub Actions | Live | فحوصات البناء والاختبارات ومسارات النشر |
| `docs/` | توثيق المشروع | Live | الهندسة المعمارية والنشر والأمان والاختبارات وخطط التطوير |
| `assets/` | أصول الهوية البصرية | Live | شعارات WATHAQ وملفات العلامة التجارية |
| `i18n/` | ملفات الترجمة | Live | ملفات اللغة، ومنها `ar.json` |
| `packages/` | حزم مشتركة | Archive | حزم التصميم ومكونات الواجهة وأدوات بنائها؛ لم يثبت أنها ضمن مسار نشر مستقل |
| `scripts/` | أدوات مساعدة | Live | أدوات إعداد Android والخطوط |
| `test/` | اختبارات Flutter | Flutter | اختبارات تطبيق Flutter |
| `website/` | صفحة موقع | Archive | يحتوي `index.html`؛ لا يوجد دليل مؤكد على دخوله في مسار النشر الحالي |

## ملفات الجذر

| المسار | النوع | الحالة | الغرض |
|---|---|---|---|
| `README.md` | توثيق | Live | وصف المشروع واتجاه البناء |
| `package.json` | إعداد Node.js | Live | تعريف الحزم وأوامر بناء الويب وCapacitor |
| `pubspec.yaml` | إعداد Flutter | Flutter | تعريف تطبيق Flutter واعتمادياته |
| `capacitor.config.ts` | إعداد Capacitor | Live | إعداد غلاف تطبيق الويب على Android |
| `.env.example` | نموذج إعداد بيئي | Live | مثال لمتغيرات البيئة |
| `.gitignore` | إعداد Git | Live | تحديد الملفات المستثناة من التتبع |

## قواعد تحديد المصدر

- واجهة الإدارة والتاجر: `platform-admin/`، والنشر عبر Vercel.
- واجهة PWA السابقة: محفوظة في `archive/web/` كمرجع مؤرشف، وليست ضمن مسار التطوير أو النشر النشط.
- تطبيق Flutter: `lib/`، قيد التطوير وليس منشورًا حاليًا.
- `web/` معزول داخل `archive/web/`؛ لا يُعامل كمصدر نشط. لا تُجرِ حذفًا للأرشيف دون مراجعة مستقلة.

## مسؤوليات الإدارة والتاجر

- **Admin — oversight only:** اعتماد التجار، الاشتراكات، المستخدمون، وسجل التدقيق.
- **Merchant — daily operations:** برامج الولاء، المكافآت، الموظفون، وQR.

## إعادة تنظيم التنفيذ

1. **Phase 1 — Audit Triggers:** Migration `20261216090000_loyalty_audit_and_merchant_suspension.sql` مطبقة على Supabase بتاريخ 2026-12-17؛ نتيجة SQL Editor `Success. No rows returned`. اختبار auto-pause والتحقق من RLS و`audit_events` ما زالا معلقين.
2. **Phase 2 — Admin Cleanup:** إزالة وظائف التاجر الثماني من `platform-admin/app.js`.
3. **Phase 3 — Merchant Programs/Rewards UI.**
4. **Phase 4 — QR RPCs.**
5. **Phase 5 — QR UI.**
6. **Phase 6 — APK + Testing.**

لا يبدأ Phase 2 ضمن تحديث التوثيق هذا؛ Phase 1 تحتاج أولاً إلى استكمال اختبارات التحقق المذكورة.

## إعدادات النشر المعتمدة

- Vercel Production Branch: `main`.
- Vercel Root Directory: `platform-admin/`.
- Auto-deploy from `main`: Yes.
- GitHub Pages: unpublished on 2026-12-05.
