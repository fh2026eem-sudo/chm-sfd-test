# 11S65 — مواصفات واجهات API وطبقة التفويض

**المشروع:** CHM-SFD V11.2  
**الفرع:** `v11.2-foundation-review`  
**المرجع الأمني السابق:** `docs/11S64_AUTHORIZATION_SECURITY_REVIEW_AR.md`  
**نوع المرحلة:** مواصفات تصميمية قابلة للمراجعة — ليست تنفيذًا تشغيليًا.

## 1. الهدف والحدود

تحدد هذه الوثيقة عقد واجهات API وقواعد التفويض الخادمي قبل إنشاء أي مسارات تشغيلية. تعتمد على نموذج Next.js App Router وTypeScript وPostgreSQL عبر `pg`، وعلى قرار استخدام Neon Managed Auth بعد موافقة منفصلة.

الحالة الفعلية التي بُني عليها التصميم:
- التطبيق الحالي يحتوي واجهة تأسيسية ومسار `GET /api/health` فقط.
- لا توجد حزمة Auth أو جلسات أو طبقة RBAC في الكود.
- Neon Auth غير مفعّل على فرع الاختبار.
- جداول RBAC المقترحة غير موجودة.
- دور `chm_sfd_preview_ro` للقراءة فقط؛ لا يجوز استخدامه لتنفيذ عمليات كتابة.
- تغطية أوراق Excel الـ33 لم تعتمد نهائيًا على مستوى كل حقل/DTO، لذلك لا يُسمح بافتراض اكتمال نماذج CRUD.

**لا تنشئ هذه المرحلة مسارات API أو جداول أو سياسات RLS، ولا تنفذ SQL، ولا تغير إعدادات Neon/Vercel، ولا تنشر.**

## 2. مبادئ التصميم

1. **الخادم هو حد الثقة:** كل Route Handler يتحقق من الجلسة والصلاحية ونطاق المورد؛ لا تكفي حماية الواجهة أو Proxy.
2. **المنع الافتراضي:** أي مستخدم/فعل/فرع غير معروف أو غير مسند يُرفض.
3. **المصادقة قبل التفويض:** لا تُستخرج هوية المستخدم من حقول يرسلها العميل أو من اسم مستخدم في Header.
4. **الفرع من مصدر موثوق:** لا يُقبل `branch_id` المرسل من المتصفح كإثبات صلاحية. يُحدد نطاق المستخدم من ربطه المعتمد في قاعدة البيانات.
5. **التحقق من المورد:** بعد فحص صلاحية الفعل، يجب التأكد أن المشروع/النشاط/الصندوق/المحضر تابع لنطاق المستخدم.
6. **أقل امتياز:** حساب اتصال التطبيق لا يكون مالك قاعدة البيانات ولا يستخدم دور Preview read-only عند اعتماد الكتابة.
7. **عمليات ذرية:** تغيير السجل وسجل التدقيق وسجل منع التكرار تتم في معاملة PostgreSQL واحدة متى أمكن.
8. **لا تسريب:** لا تكشف استجابات الرفض وجود سجلات خارج نطاق المستخدم.
9. **لا ثقة في العميل:** أسماء الحقول والأدوار والفرع والمالك ومفاتيح التخزين لا تُقبل كحقائق من الواجهة.
10. **العقود قبل CRUD:** لا تُنشأ DTOs نهائية قبل اعتماد mapping الحقول وقواعد المجال.

## 3. البنية المقترحة لطبقة الخادم

هيكل الملفات المقترح بعد اعتماد المصادقة:

```text
lib/
  auth/
    server.ts             # قراءة جلسة Neon Auth والتحقق منها
    identity.ts           # هوية موحدة من مزود المصادقة
  authorization/
    permissions.ts        # مفاتيح الصلاحيات المعتمدة
    context.ts            # تحميل صلاحيات المستخدم ونطاقاته
    authorize.ts          # requireUser / requirePermission / requireResourceScope
  api/
    errors.ts              # استجابات أخطاء موحدة
    validation.ts          # أدوات التحقق من المدخلات
    pagination.ts          # حدود pagination موحدة
    request-id.ts          # correlation/request id
  audit/
    write-event.ts         # إدراج سجل التدقيق ضمن transaction
  db/
    transaction.ts         # BEGIN/COMMIT/ROLLBACK وSET LOCAL
app/api/
  auth/[...all]/route.ts   # المسار الرسمي الذي توصي به نسخة Neon Auth المعتمدة
  v1/
    ...
```

الأسماء أعلاه تنظيم مقترح وليست ملفات موجودة حاليًا.

### 3.1 تسلسل الطلب المحمي

```mermaid
flowchart TD
  A[HTTP Request] --> B[Validate method, origin, content type]
  B --> C[Resolve Auth session on server]
  C -->|Missing or invalid| D[401 Unauthorized]
  C -->|Valid| E[Load active user and branch assignments]
  E --> F[Check permission key]
  F -->|Denied| G[403 Forbidden]
  F -->|Allowed| H[Resolve resource and verify branch scope]
  H -->|Out of scope or not found| I[404 Not Found]
  H -->|In scope| J[Validate DTO and business rules]
  J --> K[Execute scoped DB transaction]
  K --> L[Write audit and idempotency result]
  L --> M[Return minimal response]
```

لا يجوز تخطي أي خطوة عند إضافة مسار محمي. بعض الطلبات العامة مثل health قد تستثنى من المصادقة مع حصر بياناتها.

### 3.2 واجهات داخلية موحدة (توقيع مفاهيمي)

```ts
type AuthenticatedActor = {
  userId: string;            // معرف موثوق من Neon Auth
  sessionId: string;
};

type BranchScope = {
  branchId: number;
  roleKey: string;
  permissions: ReadonlySet<string>;
};

type RequestContext = {
  actor: AuthenticatedActor;
  branchScopes: readonly BranchScope[];
  requestId: string;
};

async function requireUser(request: Request): Promise<AuthenticatedActor>;
async function loadRequestContext(actor: AuthenticatedActor): Promise<RequestContext>;
function requirePermission(ctx: RequestContext, permission: string, branchId: number): void;
async function requireResourceScope(ctx: RequestContext, resource: ResourceRef): Promise<void>;
```

هذه واجهات توضيحية وليست كودًا جاهزًا؛ يجب مواءمتها مع API الرسمي لإصدار Neon Auth الذي سيُعتمد. لا تكتب تنفيذًا مخصصًا للتحقق من JWT قبل التحقق من مكتبة Neon Auth الرسمية وطرقها.

## 4. عقد الاستجابة والأخطاء

### نجاح

```json
{
  "data": {},
  "meta": {
    "requestId": "opaque-request-id"
  }
}
```

### خطأ

```json
{
  "error": {
    "code": "FORBIDDEN",
    "message": "لا تملك الصلاحية لتنفيذ هذا الإجراء",
    "requestId": "opaque-request-id"
  }
}
```

الحالات القياسية:
- `400 VALIDATION_ERROR`: مدخلات أو حقول غير مقبولة.
- `401 UNAUTHENTICATED`: جلسة غير موجودة/منتهية/غير صالحة.
- `403 FORBIDDEN`: المستخدم معروف لكن لا يملك الإذن.
- `404 NOT_FOUND`: المورد غير موجود أو خارج نطاق المستخدم؛ لا تميز بينهما عند وجود خطر تعداد.
- `409 CONFLICT`: تعارض حالة أو مفتاح idempotency مستخدم بحمولة مختلفة.
- `413 PAYLOAD_TOO_LARGE`: حجم مرفق أو طلب زائد.
- `415 UNSUPPORTED_MEDIA_TYPE`: نوع محتوى غير مسموح.
- `429 RATE_LIMITED`: تجاوز حد الطلبات.
- `500 INTERNAL_ERROR`: خطأ عام بمعرف تتبع فقط؛ لا تعرض SQL أو stack trace أو أسرار.

كل استجابة تتضمن `Cache-Control: no-store` للبيانات الخاصة. لا تضع بيانات الشكوى أو هوية صاحبها في رسائل الخطأ أو سجلات الخادم غير المحمية.

## 5. كتالوج مسارات API المقترح

المسارات تحت `/api/v1` مقترحة؛ لا توجد حاليًا. يجب تثبيت DTOs وحقولها بعد اعتماد mapping كل ورقة.

| المسار | الأفعال | الصلاحية المقترحة | النطاق |
|---|---|---|---|
| `/api/v1/me` | GET | `profile.read` | المستخدم نفسه + فروعه |
| `/api/v1/me/branches` | GET | `branch.assignment.read.self` | فروع المستخدم |
| `/api/v1/projects` | GET, POST | `project.read`, `project.create` | فرع/مشروع |
| `/api/v1/projects/:id` | GET, PATCH | `project.read`, `project.update` | الفرع المرتبط |
| `/api/v1/operations` | GET, POST | `operation.read`, `operation.create` | فرع المستخدم |
| `/api/v1/operations/:id` | GET, PATCH | `operation.read`, `operation.update` | العملية وفرعها |
| `/api/v1/operations/:id/referrals` | GET, POST | `operation.referral.read/create` | العملية |
| `/api/v1/operations/:id/followups` | GET, POST | `operation.followup.read/create` | العملية |
| `/api/v1/field-activities` | GET, POST | `field_activity.read/create` | الفرع/المشروع |
| `/api/v1/field-activities/:id` | GET, PATCH | `field_activity.read/update` | النشاط |
| `/api/v1/complaint-boxes` | GET, POST | `box.read/create` | الفرع/المشروع |
| `/api/v1/complaint-boxes/:id` | GET, PATCH | `box.read/update` | الصندوق |
| `/api/v1/complaint-boxes/:id/minutes` | GET, POST | `minute.read/create` | الصندوق |
| `/api/v1/monitoring-visits` | GET, POST | `monitoring.read/create` | الفرع/المشروع |
| `/api/v1/inventory/items` | GET | `inventory.read` | مخزن/فرع حسب القرار |
| `/api/v1/inventory/requests` | GET, POST | `inventory_request.read/create` | الفرع |
| `/api/v1/inventory/requests/:id/approve` | POST | `inventory_request.approve` | الطلب وفرعه |
| `/api/v1/attachments/presign` | POST | `attachment.upload` | سجل مسموح |
| `/api/v1/attachments/:id/download` | POST | `attachment.download` | سجل المرفق |
| `/api/v1/admin/users` | GET, POST | `user.manage` | الإدارة المخولة |
| `/api/v1/admin/users/:id/roles` | PUT | `role.assign` | نطاق إسناد المسؤول |
| `/api/v1/admin/audit-events` | GET | `audit.read` | حسب النطاق |
| `/api/v1/reports/:reportKey` | POST | `report.export` | كل صف داخل النطاق |
| `/api/v1/imports` | POST | `data_import.create` | دفعة مخولة |
| `/api/v1/imports/:id` | GET | `data_import.read` | الدفعة |

**قواعد مهمة:**
- لا يُنشأ CRUD عام ديناميكي يقبل اسم الجدول من العميل.
- لا تُتاح DELETE كعملية عامة؛ استخدم إلغاء/أرشفة محددة بدلالات العمل، وصلاحيات منفصلة، وسجل تدقيق.
- لا تفعّل عمليات اعتماد/إغلاق/إعادة فتح حتى يعتمد سير العمل والحالات.
- لا تفعّل MIS أو SMS قبل اعتماد عقود التكامل والخصوصية ومفاتيح منع التكرار.
- لا تعرض بيانات حساسة في `/me` أو قوائم المستخدمين.

## 6. مفاتيح الصلاحيات المقترحة

تُخزن الصلاحيات كمفاتيح ثابتة، ولا تستعمل أسماء الأدوار كشرط في كود المسارات.

| المجال | مفاتيح مرشحة |
|---|---|
| الملف الشخصي | `profile.read` |
| المشاريع | `project.read/create/update/archive` |
| العمليات | `operation.read/create/update/assign/close/reopen` |
| الإحالات | `operation.referral.read/create/update` |
| المتابعة | `operation.followup.read/create/update` |
| الأنشطة الميدانية | `field_activity.read/create/update` |
| الصناديق | `box.read/create/update/deactivate` |
| المحاضر | `minute.read/create/update/submit` |
| المتابعة والتقييم | `monitoring.read/create/update/submit` |
| المخزون | `inventory.read/manage` |
| طلبات المخزون | `inventory_request.read/create/approve/reject/fulfill` |
| المرفقات | `attachment.upload/download/void` |
| المستخدمون | `user.read/invite/disable` |
| الأدوار | `role.read/assign` |
| التدقيق | `audit.read` |
| التقارير | `report.read/export` |
| الاستيراد | `data_import.create/read/commit` |
| الإعدادات | `system_setting.read/update` |

هذه قائمة مرشحة لا تُفعّل تلقائيًا. يجب أن يوافق مالك النظام على الأفعال التي قد تغيّر حالة السجل، خصوصًا الإغلاق والاعتماد والتصدير.

## 7. نطاق الفرع والمشروع

### 7.1 قاعدة قرار التفويض

يسمح بالعملية فقط إذا تحققت جميع الشروط:
1. الجلسة صالحة والمستخدم نشط.
2. يوجد إسناد نشط للمستخدم إلى الفرع.
3. الإسناد يمنح مفتاح الصلاحية المطلوب.
4. المورد ينتمي فعليًا إلى الفرع المصرح به.
5. إذا كان للمستخدم إسناد مشروع أضيق، يجب أن يكون المشروع ضمن الإسناد.
6. السجل ليس محجوبًا بحالة أو حساسية تتطلب إذنًا إضافيًا.

### 7.2 الاستعلامات

- قوائم الموارد تستخدم JOIN/EXISTS مع نطاقات المستخدم في SQL، لا تجلب كل البيانات ثم تصفيها في الواجهة.
- جلب مورد مفرد يجب أن يضم شرط الفرع في الاستعلام نفسه.
- التحديث يستخدم `WHERE id = $1 AND branch_id = ANY($2)` أو علاقة موثوقة مكافئة، ويتحقق من عدد الصفوف المتأثرة.
- لا تقبل `branch_id` أو `created_by` أو `uploaded_by` أو حقول التدقيق من DTO العميل.
- يجب حسم ما إذا كان المستخدم يرتبط بفروع متعددة، وما إذا كان نطاق المشروع مستقلًا، قبل اعتماد مخطط RBAC.

## 8. معاملات PostgreSQL وRLS

### 8.1 حدود المعاملة

كل طلب يتطلب نطاقًا للفرع يستخدم اتصالًا واحدًا من Pool:
1. `BEGIN`
2. تحميل/تثبيت سياق موثوق من الخادم داخل المعاملة.
3. تنفيذ استعلامات المورد مع شروط النطاق.
4. إدراج `chm_audit_events` وسجل idempotency عند اللزوم.
5. `COMMIT`، أو `ROLLBACK` عند أي فشل.
6. إعادة الاتصال إلى Pool بعد إنهاء المعاملة.

أي سياق session-scoped على مستوى اتصال pooled قد يتسرب إلى طلب آخر؛ لذلك لا تستخدم `SET` دائمًا. إذا استُخدم إعداد PostgreSQL محلي مثل `SET LOCAL`/ `set_config(..., true)` فيجب أن يكون داخل transaction واحدة، مع التحقق من أن مصدر القيمة هو الخادم لا العميل.

**تنبيه أمني:** لا تعتمد RLS على متغير سياق يستطيع مستخدم قاعدة بيانات غير موثوق تغييره بنفسه. يجب أن تكون اتصالات قاعدة البيانات غير متاحة مباشرة للمتصفح، وأن تكون صلاحيات دور التطبيق محكومة. يلزم اختبار فعلي يثبت منع تجاوز السياسات عبر pooled connections.

### 8.2 تصميم RLS

لا تُكتب سياسات نهائية قبل تثبيت:
- مصدر user ID الموثوق من Neon Auth.
- جدول الإسناد user-branch ودورة حياة الإسناد.
- علاقة كل جدول تشغيل بالفرع (مباشرة أو عبر المشروع).
- سلوك المسؤول متعدد الفروع.
- حسابات خدمة الاستيراد/التكاملات.

لا يكفي تفعيل RLS على بعض الجداول. يجب أن تغطي جميع جداول التشغيل الحساسة، وأن تختبر Views وعمليات joins وعمليات التخزين أيضًا.

## 9. منع التكرار وعمليات الكتابة

لكل POST قابل لإعادة المحاولة:
- يتطلب `Idempotency-Key` عشوائيًا/opaque.
- يربط المفتاح بالفاعل ونوع العملية وبصمة حمولة canonical.
- إعادة المفتاح مع نفس البصمة والنتيجة المكتملة تعيد النتيجة الأصلية.
- المفتاح نفسه مع حمولة مختلفة يعيد 409.
- الطلب الجاري أو غير المحسوم لا يعاد تنفيذه تلقائيًا.
- تحديث سجل idempotency والبيانات التشغيلية والتدقيق يتم في معاملة واحدة.
- عمليات الملفات تستخدم state machine مرحلية لأن Object Storage لا يشارك في معاملة PostgreSQL.

## 10. تصميم المرفقات

تدفق مقترح:
1. `POST /api/v1/attachments/presign`: تحقق جلسة + إذن على السجل + نوع/حجم متوقع.
2. الخادم ينشئ object key عشوائيًا ضمن مسار خاص، ويصدر رابط رفع قصير العمر.
3. العميل يرفع مباشرة إلى Object Storage الخاص.
4. `POST /api/v1/attachments/:id/complete`: الخادم يتحقق من وجود الكائن وحجمه ونوعه وتوقيعه، ثم يثبت metadata في PostgreSQL.
5. الفحص الأمني/البرمجيات الضارة قبل السماح بالتنزيل، متى توفرت خدمة فحص.
6. `POST /api/v1/attachments/:id/download`: إعادة تفويض السجل ثم إصدار رابط تنزيل قصير العمر.

لا تسمح للعميل بتحديد object key أو storage bucket أو owner أو file status. التخزين خاص ولا تصدر روابط دائمة.

## 11. التحقق من المدخلات

- استخدم مخططات runtime مثل Zod بعد اعتماد dependency وإصدارها.
- لكل endpoint DTO خاص به مع قائمة حقول مسموحة صريحة.
- ارفض الخصائص الإضافية غير المعروفة للطلبات الحساسة.
- افحص طول النصوص، الأعداد، التواريخ، التعدادات، وأرقام التعريف النصية للحفاظ على الأصفار البادئة.
- لا تحول معرفات أو أرقام مشاريع إلى أعداد إذا كان مصدرها نصيًا.
- لا تثق بقيم status أو priority من دون تحقق من قائمة معتمدة.
- لا تسمح بتحديث الحقول النظامية مثل ID وbranch_id وcreated_at وcreated_by وaudit metadata من العميل.
- لا تعتمد حقول العمليات أو المتابعة أو المخزون النهائية قبل اكتمال مصفوفة 33 ورقة.

## 12. المعدلات والحدود

حدود ابتدائية للمناقشة، يجب اختبارها وضبطها قبل التشغيل:
- تسجيل الدخول/OTP/استعادة كلمة المرور: حد منخفض لكل IP ولكل هوية مطبّعة، مع منع التعداد.
- القوائم: pagination إلزامي، حد صفحة أقصى 100 سجل.
- البحث: حد أقصى لطول الاستعلام، debounce في الواجهة، rate limit.
- التقارير والتصدير: طابور/مهلة مستقلة، صلاحية صريحة، وتسجيل كل عملية.
- المرفقات: حد حجم يطابق قرار المجال (العقد المرشح الحالي 5 MiB) مع التحقق من bytes الفعلية؛ لا يعتمد على Content-Length وحده.
- الاستيراد: دفعات محدودة، dry-run أولًا، commit منفصل بصلاحية أعلى.

لا توجد أرقام إنتاجية معتمدة لهذه الحدود حتى الآن.

## 13. خريطة الاختبارات

| الاختبار | السيناريو | النتيجة |
|---|---|---|
| AUTH-01 | طلب دون جلسة لمسار محمي | 401 |
| AUTH-02 | جلسة منتهية أو مزورة | 401 |
| AUTH-03 | مستخدم موقوف | 401/403 حسب سياسة Auth |
| AUTHZ-01 | مستخدم بلا permission key | 403 |
| SCOPE-01 | مستخدم فرع A يطلب مورد فرع B | 404 أو منع لا يكشف وجود المورد |
| SCOPE-02 | تعديل branch_id في body/query | لا يغير نطاق المستخدم |
| SCOPE-03 | مورد تابع لمشروع غير مسند | رفض |
| SCOPE-04 | إسناد فرع منتهي | رفض |
| SCOPE-05 | مستخدم بفروع متعددة | يرى فقط اتحاد الفروع المعتمدة |
| INPUT-01 | حقل إضافي مثل created_by أو branch_id | رفض |
| INPUT-02 | تاريخ/تعداد/معرف غير صالح | 400 |
| CSRF-01 | Origin غير موثوق أو CSRF غير صالح | رفض |
| RATE-01 | تجاوز حد الدخول/البحث/التصدير | 429 |
| IDEM-01 | نفس المفتاح ونفس الحمولة | نتيجة واحدة دون تكرار |
| IDEM-02 | نفس المفتاح وحمولة مختلفة | 409 |
| AUDIT-01 | نجاح تعديل بيانات | حدث تدقيق داخل المعاملة |
| AUDIT-02 | فشل كتابة سجل التدقيق | Rollback للعملية |
| AUDIT-03 | محاولة تعديل/حذف سجل تدقيق | رفض |
| RLS-01 | SELECT متقاطع بين فرعين | لا صفوف خارج النطاق |
| RLS-02 | اتصال pooled بعد معاملة سابقة | لا تسرب لسياق الفرع |
| FILE-01 | MIME/امتداد/توقيع غير متطابق | رفض |
| FILE-02 | رابط تنزيل لمرفق خارج النطاق | رفض |
| FILE-03 | رابط موقع منتهي | رفض |
| EXPORT-01 | تصدير يتضمن فرعًا غير مسموح | رفض/استبعاد صارم موثق |

هذه اختبارات قبول مستقبلية؛ لم تُنفذ في هذه المرحلة لعدم وجود Auth أو API تشغيلية.

## 14. ترتيب التنفيذ بعد اعتماد المواصفات

**11S66 — اعتماد نموذج التفويض**
- اعتماد الأدوار والمسؤوليات.
- تحديد تعدد الفروع ونطاق المشروع.
- اعتماد مستويات حساسية الشكاوى وعمليات الاعتماد والإغلاق والتصدير.
- اعتماد سياسة الدعوات والتسجيل وإيقاف المستخدم.

**11S67 — تأسيس المصادقة**
- تفعيل Neon Auth على فرع الاختبار فقط بعد موافقة صريحة.
- ضبط trusted origins والبريد/التحقق/الاستعادة.
- إضافة SDK والمسارات والواجهات، واختبار الجلسات.
- لا حسابات حقيقية قبل اعتماد سياسة المستخدمين.

**11S68 — RBAC ونطاق الفرع**
- تصميم واعتماد جداول RBAC ثم migration مراجعة.
- تطبيق دوال التفويض وRLS تدريجيًا على الاختبار.
- اختبار العزل عبر فروع اصطناعية.

**11S69 — API قراءة فقط**
- بناء `/api/v1/me` ثم قوائم المشاريع والموارد بعد اعتماد DTO.
- استعلامات server-side بنطاق الفرع.
- لا كتابة تشغيلية بعد.

**11S70 — API الكتابة**
- تفعيل عمليات الإنشاء والتعديل وسير العمل بعد اختبارات الصلاحيات والتدقيق ومنع التكرار وموافقة منفصلة.

## 15. بوابات موافقة مالك النظام

لا يبدأ تنفيذ Auth/RBAC أو API تشغيلية حتى اعتماد القرارات التالية:
1. هل يمكن للمستخدم الارتباط بأكثر من فرع؟
2. هل يمكن تقييد المستخدم بمشاريع معينة داخل الفرع؟
3. ما الأدوار الفعلية ومن يعيّنها؟
4. من ينشئ/يعدل/يعتمد/يغلق/يعيد فتح الشكاوى؟
5. هل الشكاوى الحساسة أو مجهولة الهوية لها مستوى وصول خاص؟
6. من يملك صلاحية التصدير والاستيراد؟
7. هل الحسابات بالدعوة فقط؟ ومن يرسل الدعوات ويوقف المستخدم؟
8. هل تقبل حدود المرفقات المرشحة الحالية أم توجد سياسة أخرى؟

## 16. سجل التنفيذ

- تمت مراجعة ملفات `package.json`, `app/api/health/route.ts`, `lib/db.ts`, `app/page.tsx`, `app/layout.tsx`, `database/README.md`, `docs/APP_FOUNDATION_AR.md`, `docs/NEON_DOMAIN_MODEL_PLAN_AR.md`، وتقرير 11S64.
- لم يُنشأ أو يُعدّل كود التطبيق.
- لم تُضف dependencies.
- لم تُنشأ API routes.
- لم يُنفذ DDL أو migration أو SQL.
- لم تُغير Neon Auth أو RLS أو صلاحيات الأدوار.
- لم تُغير متغيرات Vercel أو تنشر أي نسخة.
- لم تُقرأ أو تُعدل بيانات تشغيلية.

**المخرج:** مواصفات API والتفويض جاهزة للمراجعة، وليست إثباتًا لوجود API أو حماية مطبقة.
