# CHM-SFD V11.2 — Test Foundation

هذه نسخة تأسيسية للمراجعة على فرع الاختبار فقط.

## الحالة الحالية
- فرع العمل: v11.2-foundation-review.
- تم إنشاء هيكل Next.js App Router وTypeScript وواجهة عربية RTL أولية.
- تم إنشاء مسار فحص /api/health ينفذ SELECT 1 فقط عند توافر CHM_DATABASE_URL.
- تم إضافة سير عمل GitHub Actions لفحص TypeScript وبناء التطبيق.
- معاينة Vercel نجحت، لكن متغير DATABASE_URL الموروث من تكامل Marketplace كان يشير إلى مورد Neon آخر (neon-purple-basket)، وليس مشروع CHM-SFD-TEST. لذلك يتجاهل التطبيق هذا المتغير ويطلب CHM_DATABASE_URL منفصلاً.
- قاعدة Neon المستهدفة: مشروع CHM-SFD-TEST، الفرع chm-sfd-test-dev. لم تُنفذ migrations أو عمليات كتابة.
- مخطط الجداول التشغيلية الحالي موجود، لكن تغطيته لحقول المصنف الـ33 لم تعتمد بعد.

## سياسة البيانات والأسرار
- لا ترفع ملفات Excel التشغيلية أو ملفات CSV المرجعية إلى هذا المستودع؛ فهي تتضمن بيانات مشاريع وأسماء أشخاص ومعلومات تشغيلية.
- لا ترفع .env أو .env.local أو رموز Vercel أو مفاتيح Neon أو بيانات اعتماد.
- لا ترفع مجلدات .git أو node_modules أو .vercel من الأرشيف المحلي.
- تُحفظ البيانات المرجعية في مساحة خاصة، وتُستورد فقط بعد مراجعة الخصوصية ومطابقة المخطط.

## ضوابط العمل
1. جميع التغييرات في فروع اختبار، ولا تُدمج إلى main تلقائياً.
2. لا تنفذ migrations أو استيراد بيانات أو نشر إنتاجي دون مراجعة منفصلة.
3. لا تُفعّل واجهات الكتابة قبل اكتمال المصادقة والصلاحيات ومطابقة حقول Excel وسجل التدقيق.
4. لا تستخدم DATABASE_URL العام لتكامل Marketplace؛ يجب إعداد CHM_DATABASE_URL لدور محدود على فرع الاختبار فقط.
5. لا تعتبر فحص الاتصال أو نجاح البناء بديلاً عن اختبارات قبول البيانات وسير العمل.

## وثائق
- docs/ARCHIVE_REVIEW_AR.md — فحص الأرشيف.
- docs/APP_FOUNDATION_AR.md — أساس التطبيق وحدود التحقق.
- docs/NEON_DOMAIN_MODEL_PLAN_AR.md — قواعد المجال وخطة نموذج البيانات.
- docs/IDEMPOTENCY_IMPLEMENTATION_AR.md — تصميم منع تكرار الطلبات.
- database/migrations/001_initial_schema.sql — مخطط أولي موجود في Neon test.
- database/proposals/002_request_ledger.sql — مقترح سجل منع التكرار؛ لم يُنفذ.
