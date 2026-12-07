# وِثاق | WATHAQ

منصة ولاء متعددة المتاجر، تجمع برامج النقاط والأختام والمكافآت في تجربة عربية راقية.

## اتجاه البناء
يعاد تأسيس المنتج على قاعدة مستقلة باسم **WATHAQ-CORE**. ملفات v0.5 وv0.6 مراجع لفهم السلوك والهوية فقط؛ لا يرتبط النظام الجديد بقاعدة NOVEXA أو بقاعدة WATHAQ القديمة.

## واجهات المنتج
- `web/`: واجهة عربية موحدة للعميل والتاجر والموظف وSuper Admin.
- `public/`: النسخة المنشورة الجاهزة للاستضافة، وتطابق مخرجات البناء.
- `app/build.mjs`: يبني `public/` مباشرة من `web/`.
- `web/` تدعم PWA، QR للعميل، ومسح QR بالكاميرا للموظف، والبحث عن البرامج والمفضلة، وصور المتاجر والمكافآت، ومخطط نشاط التاجر لآخر سبعة أيام.

## قاعدة البيانات الجديدة
- Project: **WATHAQ-CORE**
- Project ref: `ncfromrlnlotrwkgjenk`
- Region: `eu-central-1` (Frankfurt)
- الجداول تشمل: `profiles`, `merchants`, `merchant_members`, `merchant_invites`, `loyalty_programs`, `rewards`, `loyalty_accounts`, `loyalty_ledger`, `loyalty_tokens`, `favorites`, `audit_events`, `platform_admins`, `platform_settings`.
- جميع جداول `public` محمية بـ RLS.
- الأرصدة ودفتر الحركات والرموز ودعوات الموظفين لا تقبل الكتابة المباشرة من العميل.
- الاكتساب والاستبدال يتمان عبر RPCs خادمية محمية، مع قفل السجلات ورموز أحادية الاستخدام.
- تخزين صور المتاجر والمكافآت في Storage buckets مستقلة بسياسات رفع مرتبطة بعضوية التاجر.
- سجل قاعدة البيانات يحتوي على 15 هجرة مطبقة. ملف `supabase/bootstrap/wathaq-core.sql` يجمع المخطط الحالي لتهيئة مشروع جديد.

## البناء والاختبارات
```bash
node app/build.mjs
```
يجب أن تتطابق ملفات `public/` مع `web/`. يتحقق GitHub Actions من بناء الحزمة، وفحص JavaScript، وتطابق المخرجات، ويرفع artifact باسم `wathaq-core-public`.

- `supabase/tests/core_contract_tests.sql`: فحوصات RLS والصلاحيات.
- `supabase/tests/loyalty_transaction_integration.sql`: اختبار متكامل لدورة النقاط والأختام ودعوات الموظفين والاعتماد ومنع إعادة الاستخدام والمخزون. ينفذ داخل معاملة وينتهي بـ `ROLLBACK`.
- `reference/v0.6/` يحتفظ بملفات المصدر القديمة والهجرات والاختبارات التي لم تعد ضمن مسار البناء النشط.

راجع `docs/RELEASE_READINESS.md` لقائمة الإغلاق قبل الإنتاج، و`docs/SECURITY_REVIEW.md` لنتائج مراجعة الأمان والاختبارات الفعلية.

## ما يمنع الإطلاق الإنتاجي حالياً
1. إعداد Google OAuth Client وتفعيل المزود واختبار الدخول الفعلي؛ دعوات الموظفين تحتاج بعد ذلك إلى تحويل المطابقة من الهاتف إلى البريد الموثّق.
2. إنشاء أول Super Admin وفق `docs/PLATFORM_BOOTSTRAP.md`.
3. اختبارات مصادقة حقيقية، تزامن وحمل واختبار اختراق مستقل.
4. مراجعة تجربة الاستخدام على أجهزة Android فعلية، ثم نشر النسخة بعد إكمال الإعدادات.

لا تستخدم مفاتيح service-role في الواجهة، ولا تعتبر بيانات الاختبار أرصدة حقيقية.

## Android Release APK Signing

The WATHAQ Android release workflow uses a permanent JKS signing key.

Before building a signed release:

1. Create and verify the permanent keystore.
2. Store independent secure backups of the original JKS file.
3. Configure the four GitHub Actions Repository secrets:
   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_ALIAS`
   - `ANDROID_KEY_PASSWORD`
4. Run the `WATHAQ Android Release (3 APKs)` workflow manually using `workflow_dispatch`.
5. Confirm that APK signature verification succeeds before distributing the release artifacts.

See [`docs/ANDROID_SIGNING.md`](docs/ANDROID_SIGNING.md) for the complete
key-generation, backup, Codespaces, and GitHub Actions instructions.

Never commit the keystore or its Base64 representation to the repository.
