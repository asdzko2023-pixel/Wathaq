# WATHAQ — Project Map

> مرجع بنية المشروع على فرع `main`. يوضح الجدول وظيفة المسارات وحالتها، ولا يعني وصف `Live` أن كل مسار تم اختباره إنتاجيًا.

| المسار | النوع | الحالة | الغرض |
|---|---|---|---|
| `platform-admin/` | واجهة ويب للإدارة والتاجر | Live | لوحة الإدارة وبوابة التاجر؛ تشمل `index.html` و`merchant.html` وملفات JavaScript وCSS |
| `web/` | مصدر واجهة الويب وPWA | Live | مصدر واجهة WATHAQ الحالي؛ يحتوي `app.js` و`index.html` وملفات التنسيق وPWA |
| `public/` | مخرجات بناء ونشر | Archive | مخرجات البناء الناتجة من `web/` بواسطة `app/build.mjs`؛ ليست مصدر التطوير الأساسي |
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
- واجهة PWA: المصدر `web/`، ويُبنى الناتج في `public/` قبل نشر GitHub Pages.
- تطبيق Flutter: `lib/`، قيد التطوير وليس منشورًا حاليًا.
- لا تصنف `web/` أو `app/` على أنهما ميتان؛ كلاهما جزء من مسار بناء الويب.
