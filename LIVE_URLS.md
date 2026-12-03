# WATHAQ — Live URLs

> الروابط المعتمدة وملفات المصدر ومنصات الاستضافة.

| الرابط الحي | الملف المصدر | المنصة |
|---|---|---|
| https://wathaq-platform-admin.vercel.app/ | `platform-admin/index.html` | Vercel |
| https://wathaq-platform-admin.vercel.app/merchant.html | `platform-admin/merchant.html` | Vercel |
| https://asdzko2023-pixel.github.io/Wathaq/ | `web/` (build → `public/`) | GitHub Pages |

## ملاحظات

- رابط GitHub Pages أعلاه مؤكد وفق Run #116 الناجح وتحقق المستخدم من فتح الرابط.
- مصدر واجهة PWA هو `web/`; يقوم `app/build.mjs` بإنشاء ملفات النشر داخل `public/`.
- نشر GitHub Pages الإنتاجي مضبوط في سير العمل ليتم تشغيله يدويًا من `main` بعد اختيار `deploy_production=true`.
- بوابة التاجر موجودة على `merchant.html` ضمن نشر Vercel.
