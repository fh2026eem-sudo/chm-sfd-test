# واصل — عقود واجهات التكامل V1

الحالة: عقد أولي للتصميم والاختبار؛ لا يمثل endpoints منشورة.

Base path المقترح: `/api/v1`

## 1. قواعد عامة

- جميع الطلبات عبر HTTPS.
- JSON بترميز UTF-8 ما عدا رفع الملفات.
- كل طلب إرسال يحمل `Idempotency-Key` فريداً.
- الخادم يحدد المستخدم والفرع والدور من جلسة موثوقة، ولا يثق بقيم الدور القادمة من الهاتف.
- الاستجابة لا تكشف وجود سجل لا يملك المستخدم حق الاطلاع عليه.
- كل معرفات السجلات المؤقتة منفصلة عن أرقام السجلات الرسمية.

## 2. قراءة المراجع

### GET /references/operation-types
يرجع أنواع العمليات المعتمدة من CHM-SFD.

### GET /references/genders
يرجع قيم الجنس المعتمدة.

### GET /references/complainant-roles
القيم المعتمدة: مستفيد، مورد، مقاول، استشاري، فني مقيم، أخرى.

### GET /locations/governorates
### GET /locations/districts?governorateId={id}
### GET /locations/subdistricts?districtId={id}
### GET /locations/villages?subdistrictId={id}

تعاد معرفات مرجعية ثابتة مع الأسماء. يجب مطابقة المسميات مع المخطط الفعلي قبل التنفيذ.

### GET /projects?districtId={id}&subdistrictId={id}&villageId={id}
يرجع المشاريع المطابقة للموقع المحدد فقط. لا يقبل الخادم موقعاً مركباً من أسماء غير مرجعية دون تحقق. لا يعرض المشروع المنجز في قوائم الإدخال التي تشترط مشروعاً نشطاً.

## 3. المرفقات

### POST /attachments
يرفع ملفاً إلى منطقة حجر/فحص مؤقتة. الاستجابة:
- attachmentId
- status: uploaded | scanning | rejected
- fileName
- mediaType

لا يقبل إرسال العملية حتى تصبح حالة مرفق واحد على الأقل uploaded/verified وفق سياسة الفحص المعتمدة. لا يعاد رابط تخزين عام.

## 4. استقبال عمليات المستفيد

### POST /intake/operations

الحقول المقترحة:
- operationTypeId: required
- anonymous: boolean; true مسموح فقط عندما يكون operationTypeId من نوع «بلاغ»
- submitterName: required عند anonymous=false
- genderId: required وفق سياسة نموذج المستفيد
- phone: required عند استخدام الهاتف كوسيلة التحقق
- secondaryPhone: optional
- complainantRoleId: required
- email: optional
- complainedAgainst: optional
- governorateId, districtId, subdistrictId, villageId: required
- projectNumber: optional
- projectName: required
- subject: required
- summary: required
- additionalDetails: optional
- attachmentIds: required; minItems=1

استجابة القبول:
- intakeId
- receiptNumber
- status: received
- receivedAt

القبول هنا يعني حفظاً في منطقة الاستقبال فقط، ولا يعني إنشاء سجل رسمي.

## 5. إجراءات المراجعة في CHM-SFD

هذه الإجراءات محصورة بواجهة CHM-SFD وصلاحيات موظفي الفرع:
- قبول وترحيل.
- إعادة للاستكمال مع ملاحظات.
- رفض مع سبب إلزامي.

يجب تسجيل الموظف والوقت والقرار والتغييرات، وربط السجل الرسمي بمعرف الاستقبال الأصلي.

## 6. متابعة المستفيد

### GET /tracking/{receiptNumber}
يتطلب إثبات ملكية/تحقق مناسباً. لا يسمح بالاستعلام بالرقم المرجعي وحده إذا كان ذلك يكشف معلومات شخصية.

تعرض حالات مبسطة للمستفيد فقط، ولا تعرض الملاحظات الداخلية أو هوية الموظف أو تفاصيل الإحالة الداخلية.

## 7. استقبال فريق المشروع

### POST /team/submissions
يقبل نوع النموذج ومعرف المشروع والبيانات الخاصة به والمرفقات. يجب التحقق من:
- جلسة الفريق.
- الفرع والمشروع المصرح به.
- صلاحية الفريق الزمنية.
- حالة المشروع ليست «مُنجز».
- توافق مخطط النموذج مع عقد CHM-SFD.

الأنواع: field-management, awareness, box-minutes, follow-up, inventory-request.

## 8. أخطاء موحدة

- 400: بيانات غير صالحة.
- 401: جلسة غير صالحة.
- 403: لا توجد صلاحية.
- 404: مرجع غير موجود أو غير متاح للمستخدم.
- 409: تعارض/طلب مكرر.
- 413: ملف أكبر من الحد.
- 415: نوع ملف غير مسموح.
- 422: فشل قاعدة عمل.
- 429: تجاوز معدل الطلبات.
- 503: خدمة مرجعية غير متاحة.

## 9. ملاحظات غير محسومة

- طريقة التحقق من الهاتف/البريد ومزود الرسائل.
- حدود حجم وأنواع المرفقات.
- أسماء معرفات المواقع في API مقابل أعمدة المرجع.
- آلية تخزين staging ومكان تشغيل طبقة التكامل.
- حالات المتابعة التي يجوز عرضها للمستفيد.
- عقود نماذج فريق المشروع التفصيلية، ولا سيما التوعية ومحاضر الصناديق والمخزون.

لا يجوز اعتبار هذه العقود تنفيذًا فعليًا قبل مطابقتها مع مصدر CHM-SFD التجريبي واختبارها.