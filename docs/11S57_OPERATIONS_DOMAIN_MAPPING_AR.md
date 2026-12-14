# CHM-SFD V11.2 — 11S57 مطابقة نطاق العمليات وتصميم قاعدة البيانات

## حالة المستند
- الحالة: تصميم ومقترح SQL فقط؛ لم يطبق على Neon.
- المستودع: `fh2026eem-sudo/chm-sfd-test`، الفرع `v11.2-foundation-review`.
- قاعدة الفحص: مشروع `CHM-SFD-TEST`، الفرع `chm-sfd-test-dev`، قراءة فقط.
- المصدر: رؤوس الأعمدة الفعلية من المصنف التشغيلي المحدث 26 نوفمبر 2026.
- أوراق المجال الخمس لا تحتوي صفوف بيانات في المصنف المصدر (رؤوس فقط)، لذلك لا يمكن اعتماد أنواع كل القيم أو قوائم الخيارات من عينة بيانات.

## ما تم التحقق منه
- ورقة `العمليات`: 78 عمودًا بالضبط.
- ورقة `المعنيون_بالرد`: 20 عمودًا، مع تكرار رأس «تاريخ أخر إحالة» في العمودين P وQ.
- ورقة `سجل_الإحالات`: 16 عمودًا.
- ورقة `سجل_المتابعة`: 15 عمودًا.
- ورقة `التحليل_والإجراءات`: 34 عمودًا، مع تكرار رأس «ملاحظات» في العمودين P وAH.
- لا يوجد في مخطط Neon الحالي جدول `chm_operations` أو جداول المعنيين بالرد/الإحالات/سجل حركة العملية/التحليل والإجراءات.
- ورقة `العمليات` تحتوي قائمة تحقق فعلية للتصنيف الرئيسي في النطاق Z2:Z5000: مالية، قضايا فنية، قضايا تعاقدية، قضايا إدارية، قضايا ذات علاقة بعدالة التدخلات، الأثر البيئي والاجتماعي، السلامة المهنية، قضايا الفساد والاحتيال، قضايا عامة، أخرى.
- يوجد `chm_projects` مع مفتاح فريد `project_number`، وجدول `chm_branches` بمفتاح `branch_name`، وجدولا المرفقات والتدقيق الحاليان.

## مطابقة ورقة العمليات (78 حقلًا)

| # | العمود | الرأس الأصلي | عمود SQL المقترح | نوع مبدئي |
|---:|:---:|---|---|---|
| 1 | A | رقم العملية | `operation_number` | TEXT |
| 2 | B | نوع العملية | `operation_type` | TEXT |
| 3 | C | منفذ الإضافة | `created_by_name` | TEXT |
| 4 | D | تاريخ الاضافة | `added_at` | TIMESTAMPTZ |
| 5 | E | تاريخ الاستحقاق | `due_at` | DATE |
| 6 | F | حالة العملية | `operation_status` | TEXT |
| 7 | G | قناة الاستلام | `intake_channel` | TEXT |
| 8 | H | رقم الهاتف | `phone_primary` | TEXT |
| 9 | I | اسم مقدم العملية | `submitter_name` | TEXT |
| 10 | J | الجنس | `submitter_gender` | TEXT |
| 11 | K | صفة مقدم العملية | `submitter_capacity` | TEXT |
| 12 | L | رقم الجوال | `phone_secondary` | TEXT |
| 13 | M | رقم أخر/الفاكس | `fax_or_other_number` | TEXT |
| 14 | N | البريد الإلكتروني | `submitter_email` | TEXT |
| 15 | O | الفرع | `branch_name` | TEXT |
| 16 | P | المحافظة | `governorate` | TEXT؛ FK إلى الفروع |
| 17 | Q | المديرية | `district` | TEXT |
| 18 | R | العزلة | `subdistrict` | TEXT |
| 19 | S | القرية/الحي | `village_or_neighborhood` | TEXT |
| 20 | T | المشتكى ضده | `respondent_or_accused` | TEXT |
| 21 | U | الموضوع | `subject` | TEXT |
| 22 | V | ملخص العملية | `operation_summary` | TEXT |
| 23 | W | البيانات الإضافية | `additional_details` | TEXT |
| 24 | X | مرفقات العملية | `source_attachments_text` | TEXT |
| 25 | Y | درجة الحساسية | `sensitivity_level` | TEXT |
| 26 | Z | التصنيف الرئيسي | `main_category` | TEXT |
| 27 | AA | التصنيف الفرعي | `sub_category` | TEXT |
| 28 | AB | التصنيف الفرعي الثاني | `sub_category_2` | TEXT |
| 29 | AC | رقم المحضر | `minute_number` | TEXT |
| 30 | AD | الأولوية | `priority` | TEXT؛ قيد القيم «عادية/عاجلة» |
| 31 | AE | رقم المشروع | `project_number` | TEXT؛ FK إلى مرجع المشاريع |
| 32 | AF | اسم المشروع | `project_name_snapshot` | TEXT |
| 33 | AG | ضابط المشروع | `project_officer_snapshot` | TEXT |
| 34 | AH | القطاع الرئيسي | `main_sector_snapshot` | TEXT |
| 35 | AI | القطاع الفرعي | `sub_sector_snapshot` | TEXT |
| 36 | AJ | الوحدة | `unit_snapshot` | TEXT |
| 37 | AK | الممول | `funder_snapshot` | TEXT |
| 38 | AL | نوع المشروع | `project_type_snapshot` | TEXT |
| 39 | AM | رقم الاتفاقية | `agreement_number_snapshot` | TEXT |
| 40 | AN | الاتفاقية | `agreement_name_snapshot` | TEXT |
| 41 | AO | رقم العقد | `contract_number_snapshot` | TEXT |
| 42 | AP | الشريك المنفذ | `implementing_partner_snapshot` | TEXT |
| 43 | AQ | العنوان | `project_address_snapshot` | TEXT |
| 44 | AR | طبيعة المجتمع | `community_type_snapshot` | TEXT |
| 45 | AS | تاريخ البدء | `project_start_date_snapshot` | DATE |
| 46 | AT | تاريخ الانتهاء | `project_end_date_snapshot` | DATE |
| 47 | AU | مرحلة المشروع | `project_stage_snapshot` | TEXT |
| 48 | AV | الإحالة للمعنيين | `referral_required_summary` | TEXT |
| 49 | AW | المعني بالرد | `responder_name_current` | TEXT |
| 50 | AX | نص رد المعني | `responder_reply_current` | TEXT |
| 51 | AY | مرفقات رد المعني | `responder_reply_attachments_text` | TEXT |
| 52 | AZ | حالة الرد | `responder_reply_status` | TEXT |
| 53 | BA | قرار الرد | `responder_decision` | TEXT |
| 54 | BB | ملاحظات/مبررات الرد | `responder_reply_justification` | TEXT |
| 55 | BC | منفذ الإحالة | `last_referral_by` | TEXT |
| 56 | BD | تاريخ الإحالة | `last_referral_at` | DATE |
| 57 | BE | تاريخ آخر إحالة | `last_referral_date_snapshot` | DATE |
| 58 | BF | تاريخ الرد الداخلي | `internal_reply_at` | DATE |
| 59 | BG | تاريخ الاستحقاق للرد | `response_due_at` | DATE |
| 60 | BH | فترة الاستحقاق (يوم) | `response_due_days` | INTEGER |
| 61 | BI | حالة المدة/ مدة التأخير | `response_time_status` | TEXT |
| 62 | BJ | عدد مرات الإحالة/المراجعة | `referral_review_count` | INTEGER |
| 63 | BK | نص الرد النهائي | `final_reply_text` | TEXT |
| 64 | BL | قنوات الرد على الشاكي | `complainant_reply_channels` | TEXT |
| 65 | BM | نص رسالة الرد | `reply_message_text` | TEXT |
| 66 | BN | تاريخ الرد النهائي | `final_reply_at` | DATE |
| 67 | BO | منفذ الرد النهائي | `final_reply_by` | TEXT |
| 68 | BP | حالة الرد النهائي | `final_reply_status` | TEXT |
| 69 | BQ | مرفقات الإغلاق | `closure_attachments_text` | TEXT |
| 70 | BR | التقييم النهائي | `final_evaluation` | TEXT |
| 71 | BS | تطلب تطوير | `development_required` | TEXT |
| 72 | BT | تاريخ الإغلاق | `closed_at` | DATE |
| 73 | BU | منفذ الإغلاق | `closed_by` | TEXT |
| 74 | BV | نوع الإدخال | `input_type` | TEXT |
| 75 | BW | مصدر_الاستيراد | `import_source` | TEXT |
| 76 | BX | معرف_السجل_المصدر | `source_record_id` | TEXT |
| 77 | BY | تاريخ_الاستيراد | `imported_at` | TIMESTAMPTZ |
| 78 | BZ | ملاحظات | `source_notes` | TEXT |

## تصميم العلاقات
- `chm_operations`: السجل المركزي للعملية؛ يحتفظ بحقول الملخص والحالة الحالية كما وردت في ورقة العمليات، مع مفتاح داخلي `operation_id` ورقم العملية النصي `operation_number`.
- `chm_operation_responders`: قائمة المعنيين بالرد المرتبطين بالعملية؛ لا يتم دمج عدة أشخاص في خلية واحدة.
- `chm_operation_referrals`: كل إحالة سجل مستقل، مع رقم إحالة فريد ضمن العملية، وتاريخ استحقاق وحالة ورد ومرفق الرد.
- `chm_operation_history`: سجل أحداث/إجراءات العملية، منفصل تمامًا عن `chm_audit_events` التقني.
- `chm_operation_analysis`: سجل تحليل مرتبط بالعملية؛ يحفظ موضعي الملاحظات المكررين في العمودين P وAH كحقلين منفصلين مؤقتًا.
- `chm_corrective_actions`: إجراءات تصحيحية تابعة للتحليل، لدعم أكثر من إجراء لكل تحليل.
- `chm_operation_attachments`: ربط متعدد للمرفقات حسب الدور (عملية/رد/إحالة/إغلاق/إجراء تصحيحي)، مع إعادة استخدام `chm_attachments`.

## قرارات التصميم المؤقتة
1. تخزين رقم العملية ورقم الإحالة كـ`TEXT` للمحافظة على الأصفار البادئة والتنسيقات حتى فحص البيانات الفعلية.
2. تخزين الهواتف وأرقام الفاكس والمعرفات النصية كـ`TEXT` لا كأرقام.
3. اعتماد قيد «عادية» و«عاجلة» فقط لحقل الأولوية، وفق قواعد العمل المسجلة.
4. ربط المشروع بواسطة `project_number`، والفرع بواسطة `branch_name`؛ لا تُقبل قيمة مشروع/فرع غير موجودة عند تفعيل القيود.
5. الحقول المنسوخة من مرجع المشروع تحفظ كـ`*_snapshot` حتى لا يتغير عرض تاريخ العملية عند تحديث مرجع المشروع.
6. حقول الرد الحالية في `chm_operations` ملخص توافق؛ التفاصيل التاريخية الكاملة في جدول الإحالات والردود.
7. حالة «نشط» في ورقة المعنيين بالرد بقيت نصية مؤقتًا لأن قيم المصدر لم تتوفر للتحقق من تحويلها إلى Boolean.
8. الرأس المكرر في ورقة المعنيين بالرد P/Q حفظ في `last_referral_date_col_16` و`last_referral_date_col_17` دون افتراض أيهما الصحيح.
9. الرأس المكرر في ورقة التحليل والإجراءات P/AH حفظ في `source_notes_col_16` و`source_notes_col_34` دون دمج.
10. لم تضاف قيود CHECK لحالات العملية أو قناة الاستلام أو الحساسية أو حالة الإحالة لأن القوائم المعتمدة غير متاحة في المصدر المفحوص. قائمة التصنيف الرئيسي وحدها مثبتة من Data Validation في المصنف؛ تُراجع مع مرجع التصنيفات قبل فرض قيد SQL.

## ملاحظات تتطلب حسمًا قبل migration
- هل «رقم الهاتف» و«رقم الجوال» يمثلان وسيلتين مختلفتين لمقدم العملية؟ تم حفظهما منفصلين.
- هل «تاريخ آخر إحالة» المكرر في P وQ داخل المعنيين بالرد له معنى مختلف أم تكرار غير مقصود؟ لا يمكن حسمه من الرؤوس وحدها.
- ما القيم الفعلية لحقل «نشط» وحالات الإحالة والعملية وقناة الاستلام ودرجة الحساسية؟ يلزم قاموس الخيارات أو اعتماد مالك النظام.
- هل «رقم المحضر» في ورقة العمليات يشير إلى محضر فتح صندوق أم إلى مرجع محضر آخر؟ لم تتم إضافة FK قبل التحقق.
- كيف ترتبط مرفقات العملية/الرد/الإغلاق في المصدر؟ المقترح يستخدم جدول ربط علائقي، مع الاحتفاظ بنص المصدر القديم مؤقتًا.
- هل رقم العملية فريد عالميًا أم ضمن الفرع؟ المقترح الحالي يفرض تفردًا عالميًا؛ يجب مراجعة سياسة الترقيم قبل اعتماد migration.

## فحوصات السلامة
- لا يحتوي هذا المستند أو SQL المقترح على صفوف تشغيلية أو أسماء مقدمي شكاوى أو أرقام هواتف.
- لم يتم تشغيل DDL على فرع Neon الحالي أو فرع الإنتاج.
- لم يتم استيراد أي بيانات.
- لا توجد واجهات كتابة؛ يلزم لاحقًا بناء المصادقة ونطاق الفرع وسجل التدقيق واختبارات الصلاحيات قبل CRUD.

## الملف المقترح
- `database/proposals/003_operations_domain_proposal.sql` — DDL مقترح فقط، يتضمن الجداول السبعة والقيود والفهارس.