# WATHAQ — Live URLs

> الروابط المعتمدة وملفات المصدر ومنصات الاستضافة.

| الرابط الحي | الملف المصدر | المنصة |
|---|---|---|
| https://wathaq-platform-admin.vercel.app/ | `platform-admin/index.html` | Vercel |
| https://wathaq-platform-admin.vercel.app/merchant.html | `platform-admin/merchant.html` | Vercel |

## ملاحظات

- تم حذف رابط GitHub Pages التجريبي القديم من قائمة الروابط المعتمدة.
- **GitHub Pages:** unpublished on 2026-12-05. Reference commit: `b73c8776d25293f63efd5628921716b4847d3aaa`.
- مصدر واجهة PWA مؤرشف في `archive/web/`، والتركيز الحالي على تطبيق Flutter (APK).
- بوابة التاجر موجودة على `merchant.html` ضمن نشر Vercel.

## إعدادات Vercel

- Production Branch: `main`.
- Root Directory: `platform-admin/`.
- Auto-deploy from `main`: Yes.

## Android APK release

- Workflow: `.github/workflows/flutter-android-release.yml`.
- Trigger: manual only (`workflow_dispatch`).
- Signing: permanent keystore; credentials are supplied through GitHub Actions secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- APK release is separate from Vercel and is not hosted on Vercel.
