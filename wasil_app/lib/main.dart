import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const WasilApp());
const navy = Color(0xFF10234F), blue = Color(0xFF1687B8), ink = Color(0xFF273449), muted = Color(0xFF68758A);

class WasilApp extends StatelessWidget {
  const WasilApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'واصل', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: navy),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC), fontFamily: 'Arial',
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFD8E0EA))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFD8E0EA))))),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    home: const WelcomeScreen());
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  static const welcome = 'يرحب الصندوق الاجتماعي للتنمية باستقبال الشكاوى والبلاغات والملاحظات والمقترحات المقدمة من قبل المستفيدين من المشاريع والأنشطة والخدمات التي يقدمها الصندوق، ولضمان سرعة متابعة الشكوى واتخاذ الإجراءات المناسبة بشأنها، يُرجى عند تقديمها الالتزام بما يلي:';
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 8),
    Center(child: Column(children: [
      Container(width: 104, height: 104, decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(18)),
        alignment: Alignment.center, child: const Text('SFD', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 2))),
      const SizedBox(height: 10),
      const Text('الصندوق الاجتماعي للتنمية', style: TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.w800)),
      const Text('Social Fund for Development', style: TextStyle(color: muted, fontSize: 12)),
    ])),
    const SizedBox(height: 26),
    const Text('مرحباً بك في واصل', textAlign: TextAlign.center, style: TextStyle(color: navy, fontSize: 25, fontWeight: FontWeight.w800)),
    const SizedBox(height: 14),
    _Panel(child: Text(welcome, textAlign: TextAlign.justify, style: const TextStyle(color: ink, fontSize: 14, height: 1.8))),
    const SizedBox(height: 12),
    const _Hint('كتابة اسم مقدم الشكوى ورقم الهاتف وصفته.'),
    const _Hint('ذكر اسم المشروع كاملاً وتحديد المديرية والعزلة والقرية/الحي.'),
    const _Hint('كتابة المعلومات بوضوح ودقة وتحديد.'),
    const _Hint('تصوير المستند بوضوح وإرفاقه مع الشكوى أو البلاغ.'),
    const _Hint('سيتم التعامل مع الشكاوى والبلاغات بمنتهى السرية والشفافية.'),
    const SizedBox(height: 20),
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HomeScreen())),
      style: _button(), child: const Text('ابدأ الآن')),
    const SizedBox(height: 10),
    const Text('يتطلب استخدام التطبيق اتصالاً بالإنترنت.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
  ])));
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openType(BuildContext context, OpKind kind) {
    Navigator.push(context, MaterialPageRoute<void>(
      builder: (_) => SubmitterScreen(kind: kind),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('واصل'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('كيف يمكننا مساعدتك؟',
        style: TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 7),
      const Text('اختر نوع العملية التي ترغب في تقديمها.',
        style: TextStyle(color: muted)),
      const SizedBox(height: 18),
      GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.13,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: OpKind.values.map((kind) => _HomeOperationCard(
          kind: kind,
          onTap: () => openType(context, kind),
        )).toList(),
      ),
      const SizedBox(height: 18),
      _ActionCard(icon: Icons.add_comment_outlined,
        title: 'تقديم عملية جديدة',
        subtitle: 'عرض جميع أنواع العمليات',
        onTap: () => Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => const TypeScreen()))),
      _ActionCard(icon: Icons.track_changes_outlined,
        title: 'متابعة عملية سابقة',
        subtitle: 'الاستعلام عن حالة عملية باستخدام رقمها المرجعي',
        onTap: () => _info(context, 'ستُفعّل المتابعة بعد اعتماد خدمة التحقق والربط.')),
      _ActionCard(icon: Icons.groups_outlined,
        title: 'نافذة فريق المشروع',
        subtitle: 'مخصصة لأعضاء الفرق المخولين من خلال النظام المركزي',
        onTap: () => _info(context, 'ستُفعّل نافذة الفريق بعد تجهيز إدارة الصلاحيات.')),
    ]),
  );
}

class _HomeOperationCard extends StatelessWidget {
  const _HomeOperationCard({required this.kind, required this.onTap});
  final OpKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
      side: const BorderSide(color: Color(0xFFE1E7EF)),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFFEAF5FA),
              child: Icon(kind.icon, color: blue, size: 25),
            ),
            const SizedBox(height: 9),
            Text(kind.label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            const Text('بدء التقديم',
              style: TextStyle(color: muted, fontSize: 11)),
          ],
        ),
      ),
    ),
  );
}

enum OpKind { complaint, report, request, inquiry, suggestion, compliment }
extension OpKindLabel on OpKind {
  String get label => switch (this) {
    OpKind.complaint => 'شكوى', OpKind.report => 'بلاغ', OpKind.request => 'طلب',
    OpKind.inquiry => 'استفسار', OpKind.suggestion => 'مقترح', OpKind.compliment => 'إطراء'};
  IconData get icon => switch (this) {
    OpKind.complaint => Icons.report_problem_outlined, OpKind.report => Icons.campaign_outlined,
    OpKind.request => Icons.assignment_outlined, OpKind.inquiry => Icons.help_outline,
    OpKind.suggestion => Icons.lightbulb_outline, OpKind.compliment => Icons.thumb_up_alt_outlined};
}

class TypeScreen extends StatefulWidget {
  const TypeScreen({super.key});
  @override State<TypeScreen> createState() => _TypeScreenState();
}
class _TypeScreenState extends State<TypeScreen> {
  OpKind? selected;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: _bar('نوع العملية'), body: ListView(padding: const EdgeInsets.all(20), children: [
    const _StepTitle(step: 1, title: 'اختر نوع العملية', subtitle: 'حدد نوع الطلب الذي ترغب في إرساله إلى الصندوق.'),
    const SizedBox(height: 16),
    ...OpKind.values.map((kind) => Padding(padding: const EdgeInsets.only(bottom: 10),
      child: _Choice(selected: selected == kind, icon: kind.icon, title: kind.label,
        subtitle: kind == OpKind.report ? 'يمكن تقديم البلاغ دون الإفصاح عن الهوية.' : 'يتطلب تقديم بيانات مقدم العملية.',
        onTap: () => setState(() => selected = kind)))),
    const SizedBox(height: 10),
    FilledButton(onPressed: selected == null ? null : () => Navigator.push(context,
      MaterialPageRoute<void>(builder: (_) => SubmitterScreen(kind: selected!))),
      style: _button(), child: const Text('متابعة')),
  ]));
}

class SubmitterScreen extends StatefulWidget {
  const SubmitterScreen({super.key, required this.kind});
  final OpKind kind;
  @override State<SubmitterScreen> createState() => _SubmitterScreenState();
}
class _SubmitterScreenState extends State<SubmitterScreen> {
  final name = TextEditingController(), phone = TextEditingController(),
    extraPhone = TextEditingController(), email = TextEditingController(),
    against = TextEditingController();
  String? gender, role;
  bool anonymous = false;

  @override
  void dispose() {
    name.dispose(); phone.dispose(); extraPhone.dispose();
    email.dispose(); against.dispose(); super.dispose();
  }

  void next() {
    if (!anonymous && (name.text.trim().isEmpty || role == null || gender == null)) {
      _info(context, 'يرجى استكمال الاسم والجنس وصفة مقدم العملية.');
      return;
    }
    final phoneDigits = phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    final emailValue = email.text.trim();
    if (!anonymous && phoneDigits.isEmpty && emailValue.isEmpty) {
      _info(context, 'أدخل رقم الهاتف أو البريد الإلكتروني كوسيلة تواصل.');
      return;
    }
    if (!anonymous && phoneDigits.isNotEmpty &&
        (phoneDigits.length < 7 || phoneDigits.length > 15)) {
      _info(context, 'تحقق من رقم الهاتف؛ يجب أن يحتوي على 7 إلى 15 رقماً.');
      return;
    }
    if (!anonymous && emailValue.isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(emailValue)) {
      _info(context, 'يرجى إدخال بريد إلكتروني صحيح.');
      return;
    }
    final extraDigits = extraPhone.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (!anonymous && extraDigits.isNotEmpty &&
        (extraDigits.length < 7 || extraDigits.length > 15)) {
      _info(context, 'تحقق من رقم الهاتف الإضافي.');
      return;
    }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LocationProjectScreen(
      kind: widget.kind, anonymous: anonymous, name: anonymous ? '' : name.text.trim(),
      gender: anonymous ? null : gender, role: anonymous ? null : role,
      phone: anonymous ? '' : phone.text.trim(),
      extraPhone: anonymous ? '' : extraPhone.text.trim(),
      email: anonymous ? '' : emailValue, against: against.text.trim(),
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('بيانات مقدم العملية'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      _StepTitle(step: 2, title: 'بيانات مقدم ' + widget.kind.label,
        subtitle: 'لا يلزم إنشاء حساب دائم لاستخدام التطبيق.'),
      if (widget.kind == OpKind.report) ...[
        const SizedBox(height: 14),
        _Panel(child: SwitchListTile(contentPadding: EdgeInsets.zero,
          value: anonymous, activeColor: blue,
          title: const Text('تقديم البلاغ دون الإفصاح عن الهوية',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
          subtitle: const Text('هذا الخيار متاح للبلاغات فقط.',
            style: TextStyle(color: muted)),
          onChanged: (v) => setState(() => anonymous = v))),
      ],
      if (!anonymous) ...[
        const SizedBox(height: 15), const _Label('الاسم', requiredField: true),
        TextField(controller: name, decoration: const InputDecoration(hintText: 'أدخل الاسم')),
        const SizedBox(height: 12), const _Label('الجنس', requiredField: true),
        DropdownButtonFormField<String>(value: gender,
          decoration: const InputDecoration(hintText: 'اختر الجنس'),
          items: const [DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
            DropdownMenuItem(value: 'أنثى', child: Text('أنثى'))],
          onChanged: (v) => setState(() => gender = v)),
        const SizedBox(height: 12), const _Label('صفة مقدم العملية', requiredField: true),
        DropdownButtonFormField<String>(value: role,
          decoration: const InputDecoration(hintText: 'اختر الصفة'),
          items: const ['مستفيد','مورد','مقاول','استشاري','فني مقيم','أخرى']
            .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) => setState(() => role = v)),
        const SizedBox(height: 12), const _Label('رقم الهاتف أو البريد الإلكتروني', requiredField: true),
        TextField(controller: phone, keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: 'رقم الهاتف')),
        const SizedBox(height: 10),
        TextField(controller: email, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'البريد الإلكتروني')),
        const SizedBox(height: 10), const _Label('هاتف إضافي'),
        TextField(controller: extraPhone, keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: 'اختياري')),
      ] else ...[
        const SizedBox(height: 14),
        const _Panel(child: Text(
          'لن نطلب اسمك أو بيانات اتصال تعريفية في هذا المسار. احتفظ برقم الاستلام بعد الإرسال لمتابعة البلاغ وفق آلية التحقق المعتمدة.',
          style: TextStyle(color: ink, height: 1.7))),
      ],
      const SizedBox(height: 13), const _Label('الشخص المشتكى ضده'),
      TextField(controller: against, decoration: const InputDecoration(hintText: 'اختياري')),
      const SizedBox(height: 20),
      FilledButton(onPressed: next, style: _button(),
        child: const Text('متابعة إلى بيانات العملية')),
    ]),
  );
}

class LocationProjectScreen extends StatefulWidget {
  const LocationProjectScreen({super.key, required this.kind, required this.anonymous,
    required this.name, required this.gender, required this.role, required this.phone,
    required this.extraPhone, required this.email, required this.against});
  final OpKind kind;
  final bool anonymous;
  final String name, phone, extraPhone, email, against;
  final String? gender, role;
  @override State<LocationProjectScreen> createState() => _LocationProjectScreenState();
}

class _LocationProjectScreenState extends State<LocationProjectScreen> {
  final projectNumber = TextEditingController(), projectName = TextEditingController();
  @override void dispose() { projectNumber.dispose(); projectName.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('بيانات الموقع والمشروع'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 3, title: 'حدد موقع العملية', subtitle: 'تُستخدم بيانات الموقع لتصفية المشاريع وإظهار المشاريع المطابقة فقط.'),
      const SizedBox(height: 16),
      const _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.sync_problem_outlined, color: blue), SizedBox(width: 8),
          Expanded(child: Text('المرجع الجغرافي غير متصل بعد', style: TextStyle(color: navy, fontWeight: FontWeight.bold)))]),
        SizedBox(height: 8),
        Text('لن تظهر خيارات تجريبية غير موثوقة. ستُفعّل القوائم عند ربط نسخة CHM-SFD الاختبارية، وبالتسلسل: المحافظة، المديرية، العزلة، القرية/الحي.',
          style: TextStyle(color: muted, height: 1.6)),
      ])),
      const SizedBox(height: 16),
      const _Label('المحافظة'),
      const _ReferenceUnavailableField(label: 'ستُحمّل من المرجع المركزي'),
      const SizedBox(height: 12),
      const _Label('المديرية'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار المحافظة'),
      const SizedBox(height: 12),
      const _Label('العزلة'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار المديرية'),
      const SizedBox(height: 12),
      const _Label('القرية/الحي'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار العزلة'),
      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 10),
      const Text('بيانات المشروع', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 7),
      const Text('لن يعرض التطبيق إلا المشاريع المرتبطة بالموقع المحدد. يمكنك كتابة اسم المشروع حتى إذا لم يتوفر رقمه.',
        style: TextStyle(color: muted, height: 1.6)),
      const SizedBox(height: 14),
      const _Label('رقم المشروع'),
      TextField(controller: projectNumber, decoration: const InputDecoration(hintText: 'اختياري')),
      const SizedBox(height: 12),
      const _Label('اسم المشروع', requiredField: true),
      TextField(controller: projectName, decoration: const InputDecoration(hintText: 'أدخل اسم المشروع كاملاً')),
      const SizedBox(height: 20),
      FilledButton(onPressed: () {
        if (projectName.text.trim().isEmpty) {
          _info(context, 'اسم المشروع حقل إلزامي.'); return;
        }
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => DetailsScreen(
          kind: widget.kind, anonymous: widget.anonymous, name: widget.name,
          gender: widget.gender, role: widget.role, phone: widget.phone,
          extraPhone: widget.extraPhone, email: widget.email, against: widget.against,
          projectNumber: projectNumber.text.trim(),
          projectName: projectName.text.trim())));
      }, style: _button(), child: const Text('متابعة إلى تفاصيل العملية')),
      const SizedBox(height: 8),
      const Text('لا يتم إرسال أو حفظ بيانات فعلية في هذه النسخة التجريبية.',
        textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
    ]),
  );
}

class _ReferenceUnavailableField extends StatelessWidget {
  const _ReferenceUnavailableField({required this.label});
  final String label;
  @override Widget build(BuildContext context) => InputDecorator(
    decoration: const InputDecoration(enabled: false, suffixIcon: Icon(Icons.lock_outline, size: 18)),
    child: Text(label, style: const TextStyle(color: muted)),
  );
}

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.gender, required this.role, required this.phone, required this.extraPhone,
    required this.email, required this.against, required this.projectNumber, required this.projectName});
  final OpKind kind; final bool anonymous;
  final String name, phone, extraPhone, email, against, projectNumber, projectName;
  final String? gender, role;
  @override State<DetailsScreen> createState() => _DetailsScreenState();
}
class _DetailsScreenState extends State<DetailsScreen> {
  final subject = TextEditingController(), summary = TextEditingController(), additional = TextEditingController();
  final List<PlatformFile> attachments = [];
  bool picking = false;
  @override void dispose() { subject.dispose(); summary.dispose(); additional.dispose(); super.dispose(); }

  Future<void> pickAttachments() async {
    setState(() => picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true, withData: false);
      if (result != null && mounted) {
        final allowed = {'pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'};
        final rejected = <String>[];
        setState(() {
          for (final file in result.files) {
            final extension = (file.extension ?? '').toLowerCase();
            if (!allowed.contains(extension) || file.size <= 0 || file.size > 10 * 1024 * 1024) {
              rejected.add(file.name);
              continue;
            }
            if (!attachments.any((item) => item.name == file.name && item.size == file.size)) {
              attachments.add(file);
            }
          }
        });
        if (rejected.isNotEmpty && mounted) {
          _info(context, 'تم تجاهل عدد من الملفات. الصيغ المسموحة PDF وJPG وJPEG وPNG وDOC وDOCX، والحد الأقصى 10 ميجابايت للملف.');
        }
      }
    } catch (_) {
      if (mounted) _info(context, 'تعذر فتح منتقي الملفات. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: _bar('بيانات العملية'), body: ListView(padding: const EdgeInsets.all(20), children: [
    _StepTitle(step: 4, title: 'موضوع ' + widget.kind.label, subtitle: 'اكتب عنواناً واضحاً وملخصاً يشرح العملية.'),
    const SizedBox(height: 16), const _Label('الموضوع', requiredField: true),
    TextField(controller: subject, decoration: const InputDecoration(hintText: 'اكتب موضوع العملية')),
    const SizedBox(height: 13), const _Label('ملخص العملية/الشكوى', requiredField: true),
    TextField(controller: summary, minLines: 4, maxLines: 7, decoration: const InputDecoration(hintText: 'اشرح تفاصيل العملية باختصار ووضوح')),
    const SizedBox(height: 13), const _Label('بيانات إضافية'),
    TextField(controller: additional, minLines: 3, maxLines: 6, decoration: const InputDecoration(hintText: 'معلومات إضافية (اختياري)')),
    const SizedBox(height: 16),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('بيانات المشروع', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 7),
      Text('اسم المشروع: ${widget.projectName}', style: const TextStyle(color: ink)),
      if (widget.projectNumber.isNotEmpty) Text('رقم المشروع: ${widget.projectNumber}', style: const TextStyle(color: ink)),
      const SizedBox(height: 5),
      const Text('لم يتم اعتماد الموقع الجغرافي بعد؛ يلزم ربط المرجع المركزي قبل الإرسال.',
        style: TextStyle(color: muted, height: 1.5)),
    ])),
    const SizedBox(height: 13),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('تحميل المرفقات', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 7),
      const Text('إرفاق ملف واحد على الأقل إلزامي. الصيغ المسموحة: PDF وJPG وJPEG وPNG وDOC وDOCX. الحد الأقصى 10 ميجابايت لكل ملف. الاختيار محلي فقط ولا يرفعها إلى الخادم بعد.',
        style: TextStyle(color: muted, height: 1.6)),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: picking ? null : pickAttachments,
        icon: picking ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.attach_file),
        label: Text(picking ? 'جارٍ فتح الملفات...' : 'اختيار المرفقات'),
      ),
      if (attachments.isNotEmpty) ...[
        const SizedBox(height: 8),
        ...attachments.map((file) => ListTile(
          dense: true, contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.insert_drive_file_outlined, color: blue),
          title: Text(file.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${(file.size / 1024).toStringAsFixed(1)} كيلوبايت'),
          trailing: IconButton(
            tooltip: 'إزالة المرفق',
            onPressed: () => setState(() => attachments.remove(file)),
            icon: const Icon(Icons.close),
          ),
        )),
      ] else
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('لم يتم اختيار أي مرفق بعد.', style: TextStyle(color: muted))),
    ])),
    const SizedBox(height: 18),
    FilledButton(onPressed: () {
      if (subject.text.trim().isEmpty || summary.text.trim().isEmpty) { _info(context, 'يرجى إدخال الموضوع وملخص العملية.'); return; }
      if (attachments.isEmpty) { _info(context, 'إرفاق ملف واحد على الأقل إلزامي.'); return; }
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReviewScreen(
        kind: widget.kind, anonymous: widget.anonymous, name: widget.name,
        gender: widget.gender, role: widget.role, phone: widget.phone,
        extraPhone: widget.extraPhone, email: widget.email, against: widget.against,
        projectNumber: widget.projectNumber,
        projectName: widget.projectName, subject: subject.text.trim(), summary: summary.text.trim(),
        additional: additional.text.trim(), attachments: List<PlatformFile>.unmodifiable(attachments))));
    }, style: _button(), child: const Text('مراجعة البيانات قبل الإرسال')),
    const SizedBox(height: 8),
    const Text('هذه شاشة تصميم واختبار؛ لا يتم حفظ أو إرسال بيانات فعلية.', textAlign: TextAlign.center,
      style: TextStyle(color: muted, fontSize: 12)),
  ]));
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.gender, required this.role, required this.phone, required this.extraPhone,
    required this.email, required this.against, required this.projectNumber,
    required this.projectName, required this.subject, required this.summary, required this.additional,
    required this.attachments});
  final OpKind kind;
  final bool anonymous;
  final String name, phone, extraPhone, email, against, projectNumber, projectName, subject, summary, additional;
  final String? gender, role;
  final List<PlatformFile> attachments;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('مراجعة العملية'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 5, title: 'راجع بياناتك', subtitle: 'تأكد من صحة المعلومات والمرفقات قبل الإرسال.'),
      const SizedBox(height: 16),
      _ReviewSection(title: 'نوع العملية', rows: {'النوع': kind.label}),
      _ReviewSection(title: 'مقدم العملية', rows: {
        'طريقة التقديم': anonymous ? 'بلاغ دون الإفصاح عن الهوية' : 'ببيانات مقدم العملية',
        if (!anonymous && name.isNotEmpty) 'الاسم': name,
        if (!anonymous && gender != null) 'الجنس': gender!,
        if (!anonymous && role != null) 'الصفة': role!,
        if (!anonymous && phone.isNotEmpty) 'الهاتف': phone,
        if (!anonymous && extraPhone.isNotEmpty) 'هاتف إضافي': extraPhone,
        if (!anonymous && email.isNotEmpty) 'البريد الإلكتروني': email,
        if (against.isNotEmpty) 'الشخص المشتكى ضده': against,
      }),
      _ReviewSection(title: 'بيانات المشروع', rows: {
        'اسم المشروع': projectName,
        if (projectNumber.isNotEmpty) 'رقم المشروع': projectNumber,
        'الموقع': 'بانتظار ربط المرجع الجغرافي',
      }),
      _ReviewSection(title: 'تفاصيل العملية', rows: {
        'الموضوع': subject,
        'الملخص': summary,
        if (additional.isNotEmpty) 'بيانات إضافية': additional,
      }),
      _ReviewSection(title: 'المرفقات المختارة', rows: {
        'عدد الملفات': '${attachments.length}',
        'الأسماء': attachments.map((f) => f.name).join('، '),
      }),
      const SizedBox(height: 12),
      const _Panel(child: Text(
        'هذه مراجعة محلية فقط. لا يمكن إرسال العملية بعد؛ إذ لم تُربط بعد خدمة المواقع ولا خدمة رفع وفحص المرفقات ولا واجهة استقبال CHM-SFD الاختبارية.',
        style: TextStyle(color: ink, height: 1.7))),
      const SizedBox(height: 18),
      FilledButton(onPressed: () => _info(context, 'لم يتم الإرسال. ستُفعّل هذه الخطوة بعد ربط خدمات الاختبار والتحقق من المرفقات.'),
        style: _button(), child: const Text('الإرسال غير متاح حالياً')),
    ]),
  );
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.rows});
  final String title;
  final Map<String, String> rows;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 8),
      ...rows.entries.map((entry) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.key, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(entry.value, style: const TextStyle(color: ink, height: 1.5)),
        ]),
      )),
    ])),
  );
}

PreferredSizeWidget _bar(String title) => AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
  backgroundColor: Colors.white, foregroundColor: navy, elevation: 0);
ButtonStyle _button() => FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold));
void _info(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

class _Panel extends StatelessWidget {
  const _Panel({required this.child}); final Widget child;
  @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1E7EF))), child: child);
}
class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.step, required this.title, required this.subtitle});
  final int step; final String title, subtitle;
  @override Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    CircleAvatar(backgroundColor: const Color(0xFFEAF5FA), foregroundColor: blue, child: Text('$step')),
    const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: muted, height: 1.5)),
    ])),
  ]);
}
class _Label extends StatelessWidget {
  const _Label(this.text, {this.requiredField = false}); final String text; final bool requiredField;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 7),
    child: Row(children: [Text(text, style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
      if (requiredField) const Text(' *', style: TextStyle(color: Colors.red))]));
}
class _Hint extends StatelessWidget {
  const _Hint(this.text); final String text;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.only(top: 5), child: Icon(Icons.check_circle, color: blue, size: 17)),
      const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(color: ink, fontSize: 13, height: 1.6))),
    ]));
}
class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Card(color: Colors.white, elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1E7EF))),
    child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: CircleAvatar(backgroundColor: const Color(0xFFEAF5FA), child: Icon(icon, color: blue)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(subtitle)),
      trailing: const Icon(Icons.chevron_left), onTap: onTap));
}
class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.icon, required this.title, required this.subtitle, required this.onTap});
  final bool selected; final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context) => InkWell(borderRadius: BorderRadius.circular(15), onTap: onTap,
    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
      color: selected ? const Color(0xFFEAF5FA) : Colors.white, borderRadius: BorderRadius.circular(15),
      border: Border.all(color: selected ? blue : const Color(0xFFE1E7EF), width: selected ? 1.5 : 1)),
      child: Row(children: [
        CircleAvatar(backgroundColor: Colors.white, child: Icon(icon, color: blue)),
        const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
        ])),
        Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? blue : muted),
      ])));
}
).hasMatch(emailValue)) {
      _info(context, 'يرجى إدخال بريد إلكتروني صحيح.'); return;
    }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LocationProjectScreen(
      kind: widget.kind, anonymous: anonymous, name: name.text.trim(), phone: phone.text.trim(),
      email: emailValue, against: against.text.trim())));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: _bar('بيانات مقدم العملية'), body: ListView(padding: const EdgeInsets.all(20), children: [
    _StepTitle(step: 2, title: 'بيانات مقدم ' + widget.kind.label, subtitle: 'لا يلزم إنشاء حساب دائم لاستخدام التطبيق.'),
    if (widget.kind == OpKind.report) ...[
      const SizedBox(height: 14),
      _Panel(child: SwitchListTile(contentPadding: EdgeInsets.zero, value: anonymous, activeColor: blue,
        title: const Text('تقديم البلاغ دون الإفصاح عن الهوية', style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
        subtitle: const Text('هذا الخيار متاح للبلاغات فقط.', style: TextStyle(color: muted)),
        onChanged: (v) => setState(() => anonymous = v))),
    ],
    if (!anonymous) ...[
      const SizedBox(height: 15), const _Label('الاسم', requiredField: true),
      TextField(controller: name, decoration: const InputDecoration(hintText: 'أدخل الاسم')),
      const SizedBox(height: 12), const _Label('الجنس', requiredField: true),
      DropdownButtonFormField<String>(value: gender, decoration: const InputDecoration(hintText: 'اختر الجنس'),
        items: const [DropdownMenuItem(value: 'ذكر', child: Text('ذكر')), DropdownMenuItem(value: 'أنثى', child: Text('أنثى'))],
        onChanged: (v) => setState(() => gender = v)),
      const SizedBox(height: 12), const _Label('صفة مقدم العملية', requiredField: true),
      DropdownButtonFormField<String>(value: role, decoration: const InputDecoration(hintText: 'اختر الصفة'),
        items: const ['مستفيد','مورد','مقاول','استشاري','فني مقيم','أخرى'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => role = v)),
      const SizedBox(height: 12), const _Label('رقم الهاتف أو البريد الإلكتروني', requiredField: true),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'رقم الهاتف')),
      const SizedBox(height: 10),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'البريد الإلكتروني')),
      const SizedBox(height: 10), const _Label('هاتف إضافي'),
      TextField(controller: extraPhone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'اختياري')),
    ] else ...[
      const SizedBox(height: 14),
      const _Panel(child: Text('لن نطلب اسمك أو بيانات اتصال تعريفية في هذا المسار. احتفظ برقم الاستلام الذي سيصدر بعد الإرسال لمتابعة البلاغ وفق آلية التحقق المعتمدة.',
        style: TextStyle(color: ink, height: 1.7))),
    ],
    const SizedBox(height: 13), const _Label('الشخص المشتكى ضده'),
    TextField(controller: against, decoration: const InputDecoration(hintText: 'اختياري')),
    const SizedBox(height: 20),
    FilledButton(onPressed: next, style: _button(), child: const Text('متابعة إلى بيانات العملية')),
  ]));

class LocationProjectScreen extends StatefulWidget {
  const LocationProjectScreen({super.key, required this.kind, required this.anonymous,
    required this.name, required this.phone, required this.email, required this.against});
  final OpKind kind;
  final bool anonymous;
  final String name, phone, email, against;
  @override State<LocationProjectScreen> createState() => _LocationProjectScreenState();
}

class _LocationProjectScreenState extends State<LocationProjectScreen> {
  final projectNumber = TextEditingController(), projectName = TextEditingController();
  @override void dispose() { projectNumber.dispose(); projectName.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('بيانات الموقع والمشروع'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 3, title: 'حدد موقع العملية', subtitle: 'تُستخدم بيانات الموقع لتصفية المشاريع وإظهار المشاريع المطابقة فقط.'),
      const SizedBox(height: 16),
      const _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.sync_problem_outlined, color: blue), SizedBox(width: 8),
          Expanded(child: Text('المرجع الجغرافي غير متصل بعد', style: TextStyle(color: navy, fontWeight: FontWeight.bold)))]),
        SizedBox(height: 8),
        Text('لن تظهر خيارات تجريبية غير موثوقة. ستُفعّل القوائم عند ربط نسخة CHM-SFD الاختبارية، وبالتسلسل: المحافظة، المديرية، العزلة، القرية/الحي.',
          style: TextStyle(color: muted, height: 1.6)),
      ])),
      const SizedBox(height: 16),
      const _Label('المحافظة'),
      const _ReferenceUnavailableField(label: 'ستُحمّل من المرجع المركزي'),
      const SizedBox(height: 12),
      const _Label('المديرية'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار المحافظة'),
      const SizedBox(height: 12),
      const _Label('العزلة'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار المديرية'),
      const SizedBox(height: 12),
      const _Label('القرية/الحي'),
      const _ReferenceUnavailableField(label: 'تُتاح بعد اختيار العزلة'),
      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 10),
      const Text('بيانات المشروع', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 7),
      const Text('لن يعرض التطبيق إلا المشاريع المرتبطة بالموقع المحدد. يمكنك كتابة اسم المشروع حتى إذا لم يتوفر رقمه.',
        style: TextStyle(color: muted, height: 1.6)),
      const SizedBox(height: 14),
      const _Label('رقم المشروع'),
      TextField(controller: projectNumber, decoration: const InputDecoration(hintText: 'اختياري')),
      const SizedBox(height: 12),
      const _Label('اسم المشروع', requiredField: true),
      TextField(controller: projectName, decoration: const InputDecoration(hintText: 'أدخل اسم المشروع كاملاً')),
      const SizedBox(height: 20),
      FilledButton(onPressed: () {
        if (projectName.text.trim().isEmpty) {
          _info(context, 'اسم المشروع حقل إلزامي.'); return;
        }
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => DetailsScreen(
          kind: widget.kind, anonymous: widget.anonymous, name: widget.name,
          gender: widget.gender, role: widget.role, phone: widget.phone,
          extraPhone: widget.extraPhone, email: widget.email, against: widget.against,
          projectNumber: projectNumber.text.trim(),
          projectName: projectName.text.trim())));
      }, style: _button(), child: const Text('متابعة إلى تفاصيل العملية')),
      const SizedBox(height: 8),
      const Text('لا يتم إرسال أو حفظ بيانات فعلية في هذه النسخة التجريبية.',
        textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
    ]),
  );
}

class _ReferenceUnavailableField extends StatelessWidget {
  const _ReferenceUnavailableField({required this.label});
  final String label;
  @override Widget build(BuildContext context) => InputDecorator(
    decoration: const InputDecoration(enabled: false, suffixIcon: Icon(Icons.lock_outline, size: 18)),
    child: Text(label, style: const TextStyle(color: muted)),
  );
}

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.gender, required this.role, required this.phone, required this.extraPhone,
    required this.email, required this.against, required this.projectNumber, required this.projectName});
  final OpKind kind; final bool anonymous;
  final String name, phone, extraPhone, email, against, projectNumber, projectName;
  final String? gender, role;
  @override State<DetailsScreen> createState() => _DetailsScreenState();
}
class _DetailsScreenState extends State<DetailsScreen> {
  final subject = TextEditingController(), summary = TextEditingController(), additional = TextEditingController();
  final List<PlatformFile> attachments = [];
  bool picking = false;
  @override void dispose() { subject.dispose(); summary.dispose(); additional.dispose(); super.dispose(); }

  Future<void> pickAttachments() async {
    setState(() => picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true, withData: false);
      if (result != null && mounted) {
        setState(() {
          for (final file in result.files) {
            if (!attachments.any((item) => item.name == file.name && item.size == file.size)) {
              attachments.add(file);
            }
          }
        });
      }
    } catch (_) {
      if (mounted) _info(context, 'تعذر فتح منتقي الملفات. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: _bar('بيانات العملية'), body: ListView(padding: const EdgeInsets.all(20), children: [
    _StepTitle(step: 4, title: 'موضوع ' + widget.kind.label, subtitle: 'اكتب عنواناً واضحاً وملخصاً يشرح العملية.'),
    const SizedBox(height: 16), const _Label('الموضوع', requiredField: true),
    TextField(controller: subject, decoration: const InputDecoration(hintText: 'اكتب موضوع العملية')),
    const SizedBox(height: 13), const _Label('ملخص العملية/الشكوى', requiredField: true),
    TextField(controller: summary, minLines: 4, maxLines: 7, decoration: const InputDecoration(hintText: 'اشرح تفاصيل العملية باختصار ووضوح')),
    const SizedBox(height: 13), const _Label('بيانات إضافية'),
    TextField(controller: additional, minLines: 3, maxLines: 6, decoration: const InputDecoration(hintText: 'معلومات إضافية (اختياري)')),
    const SizedBox(height: 16),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('بيانات المشروع', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 7),
      Text('اسم المشروع: ${widget.projectName}', style: const TextStyle(color: ink)),
      if (widget.projectNumber.isNotEmpty) Text('رقم المشروع: ${widget.projectNumber}', style: const TextStyle(color: ink)),
      const SizedBox(height: 5),
      const Text('لم يتم اعتماد الموقع الجغرافي بعد؛ يلزم ربط المرجع المركزي قبل الإرسال.',
        style: TextStyle(color: muted, height: 1.5)),
    ])),
    const SizedBox(height: 13),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('تحميل المرفقات', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 7),
      const Text('إرفاق ملف واحد على الأقل إلزامي. اختر الملفات من جهازك؛ الاختيار محلي فقط ولا يرفعها إلى الخادم بعد.',
        style: TextStyle(color: muted, height: 1.6)),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: picking ? null : pickAttachments,
        icon: picking ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.attach_file),
        label: Text(picking ? 'جارٍ فتح الملفات...' : 'اختيار المرفقات'),
      ),
      if (attachments.isNotEmpty) ...[
        const SizedBox(height: 8),
        ...attachments.map((file) => ListTile(
          dense: true, contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.insert_drive_file_outlined, color: blue),
          title: Text(file.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${(file.size / 1024).toStringAsFixed(1)} كيلوبايت'),
          trailing: IconButton(
            tooltip: 'إزالة المرفق',
            onPressed: () => setState(() => attachments.remove(file)),
            icon: const Icon(Icons.close),
          ),
        )),
      ] else
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('لم يتم اختيار أي مرفق بعد.', style: TextStyle(color: muted))),
    ])),
    const SizedBox(height: 18),
    FilledButton(onPressed: () {
      if (subject.text.trim().isEmpty || summary.text.trim().isEmpty) { _info(context, 'يرجى إدخال الموضوع وملخص العملية.'); return; }
      if (attachments.isEmpty) { _info(context, 'إرفاق ملف واحد على الأقل إلزامي.'); return; }
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReviewScreen(
        kind: widget.kind, anonymous: widget.anonymous, name: widget.name, phone: widget.phone,
        email: widget.email, against: widget.against, projectNumber: widget.projectNumber,
        projectName: widget.projectName, subject: subject.text.trim(), summary: summary.text.trim(),
        additional: additional.text.trim(), attachments: List<PlatformFile>.unmodifiable(attachments))));
    }, style: _button(), child: const Text('مراجعة البيانات قبل الإرسال')),
    const SizedBox(height: 8),
    const Text('هذه شاشة تصميم واختبار؛ لا يتم حفظ أو إرسال بيانات فعلية.', textAlign: TextAlign.center,
      style: TextStyle(color: muted, fontSize: 12)),
  ]));

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.phone, required this.email, required this.against, required this.projectNumber,
    required this.projectName, required this.subject, required this.summary, required this.additional,
    required this.attachments});
  final OpKind kind;
  final bool anonymous;
  final String name, phone, email, against, projectNumber, projectName, subject, summary, additional;
  final List<PlatformFile> attachments;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('مراجعة العملية'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 5, title: 'راجع بياناتك', subtitle: 'تأكد من صحة المعلومات والمرفقات قبل الإرسال.'),
      const SizedBox(height: 16),
      _ReviewSection(title: 'نوع العملية', rows: {'النوع': kind.label}),
      _ReviewSection(title: 'مقدم العملية', rows: {
        'طريقة التقديم': anonymous ? 'بلاغ دون الإفصاح عن الهوية' : 'ببيانات مقدم العملية',
        if (!anonymous && name.isNotEmpty) 'الاسم': name,
        if (!anonymous && phone.isNotEmpty) 'الهاتف': phone,
        if (!anonymous && email.isNotEmpty) 'البريد الإلكتروني': email,
        if (against.isNotEmpty) 'الشخص المشتكى ضده': against,
      }),
      _ReviewSection(title: 'بيانات المشروع', rows: {
        'اسم المشروع': projectName,
        if (projectNumber.isNotEmpty) 'رقم المشروع': projectNumber,
        'الموقع': 'بانتظار ربط المرجع الجغرافي',
      }),
      _ReviewSection(title: 'تفاصيل العملية', rows: {
        'الموضوع': subject,
        'الملخص': summary,
        if (additional.isNotEmpty) 'بيانات إضافية': additional,
      }),
      _ReviewSection(title: 'المرفقات المختارة', rows: {
        'عدد الملفات': '${attachments.length}',
        'الأسماء': attachments.map((f) => f.name).join('، '),
      }),
      const SizedBox(height: 12),
      const _Panel(child: Text(
        'هذه مراجعة محلية فقط. لا يمكن إرسال العملية بعد؛ إذ لم تُربط بعد خدمة المواقع ولا خدمة رفع وفحص المرفقات ولا واجهة استقبال CHM-SFD الاختبارية.',
        style: TextStyle(color: ink, height: 1.7))),
      const SizedBox(height: 18),
      FilledButton(onPressed: () => _info(context, 'لم يتم الإرسال. ستُفعّل هذه الخطوة بعد ربط خدمات الاختبار والتحقق من المرفقات.'),
        style: _button(), child: const Text('الإرسال غير متاح حالياً')),
    ]),
  );
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.rows});
  final String title;
  final Map<String, String> rows;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 8),
      ...rows.entries.map((entry) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.key, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(entry.value, style: const TextStyle(color: ink, height: 1.5)),
        ]),
      )),
    ])),
  );
}

PreferredSizeWidget _bar(String title) => AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
  backgroundColor: Colors.white, foregroundColor: navy, elevation: 0);
ButtonStyle _button() => FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold));
void _info(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

class _Panel extends StatelessWidget {
  const _Panel({required this.child}); final Widget child;
  @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1E7EF))), child: child);
}
class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.step, required this.title, required this.subtitle});
  final int step; final String title, subtitle;
  @override Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    CircleAvatar(backgroundColor: const Color(0xFFEAF5FA), foregroundColor: blue, child: Text('$step')),
    const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: muted, height: 1.5)),
    ])),
  ]);
}
class _Label extends StatelessWidget {
  const _Label(this.text, {this.requiredField = false}); final String text; final bool requiredField;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 7),
    child: Row(children: [Text(text, style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
      if (requiredField) const Text(' *', style: TextStyle(color: Colors.red))]));
}
class _Hint extends StatelessWidget {
  const _Hint(this.text); final String text;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.only(top: 5), child: Icon(Icons.check_circle, color: blue, size: 17)),
      const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(color: ink, fontSize: 13, height: 1.6))),
    ]));
}
class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Card(color: Colors.white, elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1E7EF))),
    child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: CircleAvatar(backgroundColor: const Color(0xFFEAF5FA), child: Icon(icon, color: blue)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(subtitle)),
      trailing: const Icon(Icons.chevron_left), onTap: onTap));
}
class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.icon, required this.title, required this.subtitle, required this.onTap});
  final bool selected; final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context) => InkWell(borderRadius: BorderRadius.circular(15), onTap: onTap,
    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
      color: selected ? const Color(0xFFEAF5FA) : Colors.white, borderRadius: BorderRadius.circular(15),
      border: Border.all(color: selected ? blue : const Color(0xFFE1E7EF), width: selected ? 1.5 : 1)),
      child: Row(children: [
        CircleAvatar(backgroundColor: Colors.white, child: Icon(icon, color: blue)),
        const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
        ])),
        Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? blue : muted),
      ])));
}
