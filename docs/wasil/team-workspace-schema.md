# Wasil team workspace — form schema baseline

Source: the updated CHM-SFD operating workbook (26 November 2026). This document records the Arabic sheet names and first-row field labels as the baseline for the separate Wasil team workspace. It does not enable writes or change CHM-SFD.

## Modules and canonical form identifiers

| API formType | Source sheet | Purpose |
|---|---|---|
| `field_activity` | `الإدارة_الميدانية` | Field activity master record |
| `awareness_day` | `تفاصيل_أيام_التوعية` | One row per awareness day |
| `beneficiary_awareness` | `توعية_المستفيدين` | Beneficiary awareness activity |
| `poster_placement` | `تعليق_الملصقات` | Posters issued, used, returned |
| `brochure_delivery` | `تسليم_البرشورات` | Brochure handover and distribution |
| `minute_book_delivery` | `تسليم_دفتر_المحاضر` | Complaint-box minute-book handover |
| `complaint_box_placement` | `تعليق_صندوق_الشكاوى` | Complaint-box installation |
| `complaint_board_placement` | `تعليق_لوحات_الشكاوى` | Complaint-board installation |
| `complaint_box_register` | `صناديق_الشكاوى_الميدانية` | Field complaint-box register |
| `complaint_box_minutes` | `محاضر_فتح_صناديق_الشكاوى` | Box opening minutes and counts |
| `project_followup` | `المتابعة_والتقييم` | Monitoring and evaluation report |
| `inventory_movement` | `المخزون` | Stock receipt / issue movement |
| `inventory_request` | `طلبات_المخزون` | Project stock request |

## Required shared envelope

Every team submission must carry:
- authenticated `userId` from a verified Neon Managed Better Auth JWT (never from request JSON);
- `projectId` selected from the active grants returned by the server;
- `formType` from the allowlist above;
- `schemaVersion` (initially 1);
- validated `formData` object;
- server-generated submission ID and receipt number;
- server timestamp and append-only audit event;
- attachment IDs issued by the server, with scan state retained as pending until malware scanning is implemented.

The API must re-check the project grant, project active/completion status, permission for the exact formType, and assignment expiry on every request. UI-side checks are not authorization.

## Workbook field labels

### Field activity — `الإدارة_الميدانية`
معرف النشاط، رقم السجل، نوع التوعية، نوع المشروع، الفرع، رقم المشروع، اسم المشروع، ضابط المشروع، القطاع الرئيسي، القطاع الفرعي، الوحدة، الممول، رقم الاتفاقية، الاتفاقية، رقم العقد، الشريك المنفذ، العنوان، طبيعة المجتمع، تاريخ البدء، تاريخ الانتهاء، منفذ التوعية، نوع اللجنة، المتدربين ذكور، المتدربين اناث، اجمالي المتدربين، فريق المشروع المتدربين، فتي، استشاري، مجتمعي، أخرى، عدد المستفيدين المباشرين الذكور، عدد المستفيدين المباشرين الاناث، اجمالي المستفيدين المباشرين، عدد المستفيدين الغير مباشرين الذكور، عدد المستفيدين الغير مباشرين الاناث، اجمالي المستفيدين الغير مباشرين، اجمالي مجتمع المشروع، عدد الملصقات، عدد البروشورات، عدد الصناديق، تاريخ تعليق الصندوق، مكان تعليق الصندوق، من قام باختيار الموقع، سبب اختبار الموقع، سبب عدم التعليق، هل توجد لجنة مجتمعية؟، توعية المستفيدين، تعليق الصندوق، تعليق الملصقات، توزيع البرشورات، تسليم ذفتر المحاضر، تعليق اللوحة الارشادية، حالة النشاط، نوع النشاط التفصيلي، مكان التدريب، وصف النشاط، صور، عدد التقارير، تاريخ الاعتماد، اعتمد بواسطة، تاريخ الاضافة، عدد المراجعات، ملاحظات المراجعة، صور تدريب للجنة، حالة المشروع، ملاحظات.

### Awareness day — `تفاصيل_أيام_التوعية`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، اسم المشروع، نوع المشروع، تسلسل اليوم، تاريخ التوعية، مكان التنفيذ، وصف النشاط، عدد المستفيدين المباشرين الذكور، عدد المستفيدين المباشرين الاناث، اجمالي المستفيدين المباشرين، عدد المستفيدين الغير مباشرين الذكور، عدد المستفيدين الغير مباشرين الاناث، اجمالي المستفيدين الغير مباشرين، اجمالي مجتمع المشروع، صور التوعية، التقرير/الاستمارة، مدخل البيانات، تاريخ الإدخال، ملاحظات.

### Beneficiary awareness — `توعية_المستفيدين`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، اسم المشروع، نوع المشروع، تسلسل اليوم، تاريخ التوعية، مكان التنفيذ، وصف النشاط، عدد الذكور المباشرين، عدد الإناث المباشرين، إجمالي المستفيدين المباشرين، عدد الذكور الغير المباشرين، عدد الإناث الغير المباشرين، إجمالي المستفيدين الغير المباشرين، اجمالي مجتمع المشروع، صور التوعية، التقرير/الاستمارة، مدخل البيانات، تاريخ الإدخال، ملاحظات.

### Posters — `تعليق_الملصقات`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، اسم المشروع، تعليق الملصقات؟، عدد الملصقات المستخدمة في التوعية، مكان تعليق المصقات، الكمية المسلمة لمنفذ التوعية، الكمية التي تم استخدامها، الكمية المسترجعة، الكمية المسلمة لفريق المشروع، سبب استرجاع الملصقات، سبب عدم تعليق المصقات، صور تعليق الملصقات وتوزيع البرشورات، تاريخ الإدخال، مدخل البيانات، ملاحظات.

### Brochures — `تسليم_البرشورات`
معرف النشاط، رقم السجل، الفرع، معرف النشاط، رقم النشاط، رقم المشروع، اسم المشروع، تسليم البرشورات؟، عدد البرشروات الموزعه، لمن تم تسليم البرشورات، الكمية المسلمة لمنفذ التوعية، الكمية التي تم توزيعها، الكمية المسترجعة، الكمية المسلمة لفريق المشروع، سبب استرجاع البرشروات، سبب عدم توزيع البرشورات، صور توزيع البرشورات وتعليق الملصقات، تاريخ الإدخال، مدخل البيانات، ملاحظات.

### Minute-book delivery — `تسليم_دفتر_المحاضر`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، هل تم تسليم محاضر فتح صندوق الشكاوى؟، الشخص الذي أستلم الدفتر، الصفه، التلفون، تلفون أخر، تاريخ تسليم دفتر المحاضر، صور تسليم دفتر المحاضر، تاريخ الإدخال، سبب عدم التسليم، مدخل البيانات، ملاحظات.

### Complaint-box placement — `تعليق_صندوق_الشكاوى`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، اسم المشروع، هل تم تعليق صندوق الشكاوى؟، عدد الصناديق المعلقة، رقم الصندوق، تاريخ تعليق الصندوق، مكان التعليق، سبب اختيار المكان، من قام بالاختيار، حالة الصندوق، سبب عدم تعليق الصندوق، صور تعليق الصندوق، تاريخ الاضافة، مدخل البيانات، حالة المشروع، ملاحظات.

### Complaint-board placement — `تعليق_لوحات_الشكاوى`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، هل تم تعليق لوحة الشكاوى؟، مكان تعليق اللوحة، سبب اختيار المكان، عدد اللوحات المعلقة، صور تعليق اللوحة، تاريخ الإدخال، سبب عدم التعليق، مدخل البيانات، ملاحظات.

### Complaint-box register — `صناديق_الشكاوى_الميدانية`
معرف النشاط، رقم السجل، الفرع، رقم المشروع، اسم المشروع، ضابط المشروع، القطاع الرئيسي، القطاع الفرعي، الوحدة، الممول، رقم الاتفاقية، الاتفاقية، رقم العقد، الشريك المنفذ، العنوان، طبيعة المجتمع، تاريخ البدء، تاريخ الانتهاء، رقم الصندوق، تاريخ تعليق الصندوق، مكان التعليق، سبب اختيار المكان، من قام بالاختيار، عدد الصناديق، حالة الصندوق، صور تعليق الصندوق، تاريخ الاضافة، منفذ الإضافة، حالة المشروع، ملاحظات.

### Complaint-box minutes — `محاضر_فتح_صناديق_الشكاوى`
معرف النشاط، رقم السجل، رقم المحضر، رقم الصندوق، رقم المشروع، اسم المشروع، الفرع، ضابط المشروع، القطاع الرئيسي، القطاع الفرعي، الوحدة، الممول، رقم الاتفاقية، الاتفاقية، رقم العقد، الشريك المنفذ، العنوان، طبيعة المجتمع، تاريخ البدء، تاريخ الانتهاء، تركيب الصندوق، عدد الصناديق، نوع الصندوق، حالة الصندوق، تاريخ تعليق الصندوق، مكان التعليق، تاريخ إدخال المحضر، تاريخ استلام المحضر، عدد الوثائق بالصندوق، عدد الوثائق المرفوضه، عدد الوثائق المقبوله، عدد الشكاوى، عدد البلاغات، عدد الطلبات، عدد المقترحات، عدد الاستعلامات، عدد الإطراءات، سبب الرفض، حالة التأخير، عدد أيام تأخير ادراج المحضر، أسباب تأخير الادخال، التاريخ المتوقع لاستلام المحضر، مدة تأخير تسليم المحضر بالأيام، أسباب تأخير تسليم المحضر، تاريخ فتح الصندوق، التاريخ المتوقع للفتح، تاريخ آخر فتح للصندوق، عدد أيام تأخير فتح الصندوق، أسباب التأخير، صور تعليق الصندوق، تاريخ الانشاء، منفذ الإضافة، حالة المشروع، ملاحظات.

### Inventory movement — `المخزون`
معرف النشاط، رقم الحركة، الفرع، التاريخ، نوع الحركة، الصنف، الكمية، الوحدة، من/إلى، رقم المشروع، اسم المشروع، ملاحظات، المستخدم، منفذ الاضافة، ملاحظات.

### Inventory request — `طلبات_المخزون`
معرف النشاط، رقم الطلب، الفرع، التاريخ، الصنف، الكمية المطلوبة، الغرض، الحالة، ناريخ الاستلام، تاريخ الاستلام المتوقع، مدة التاخير، ملاحظات، المعتمد بواسطة، منفذ الاضافة، ملاحظات.

### Project follow-up — `المتابعة_والتقييم`
معرف النشاط، رقم المتابعة، الفرع، رقم المشروع، اسم المشروع، ضابط المشروع، القطاع الرئيسي، القطاع الفرعي، الوحده، الممول، رقم الاتفاقية، الاتفاقية، رقم العقد، الشريك المنفذ، العنوان، طبيعة المجتمع، تاريخ البدء، تاريخ الانتهاء، منفذ المتابعة، نوع المتابعة، الهدف، ملاحظات الزيارة، النتيجة، التوصيات، الإجراءات المطلوبة، تاريخ بدء المتابعة، تاريخ الانتهاء من المتابعة، حالة المتابعة، موعد المتابعة القادمة، حالة المشروع، نوع المشروع، حالة التوعية بالمشروع، تاريخ انشاء التقرير، صور المتابعة، المرفقات، منفذ الإضافة، ملاحظات.

## Important implementation notes

- The workbook contains repeated labels in some sheets (for example `معرف النشاط` in `تسليم_البرشورات`, and repeated `ملاحظات` columns). Do not use the Arabic label as a unique JSON key for those fields. The implementation must preserve column position using stable internal keys or arrays and map labels only for display.
- Numeric counts and stock quantities must be validated as non-negative numbers; dates must be parsed strictly; project/branch fields must be server-derived from the selected authorized project wherever possible.
- Do not treat a submitted report as an approved CHM-SFD record. Team submissions remain in Wasil review state until the CHM-SFD reviewer approves or returns them.
- The existing TEST database currently has zero team access grants. No staff member has access until an authorized administrator provisions grants.
- No role-permission matrix has been assumed in this document. The grant service must reject unknown `role_code` values until an approved matrix is implemented.
