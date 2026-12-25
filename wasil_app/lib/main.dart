import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'intake_submission.dart';
import 'wasil_api_intake_repository.dart';
import 'wasil_reference_repository.dart';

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
      const Text('بوابة واصل', style: TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('اختر مساحة الاستخدام المناسبة لك.', style: TextStyle(color: muted)),
      const SizedBox(height: 16),
      _ActionCard(icon: Icons.assignment_ind_outlined,
        title: 'تقديم عملية للمستفيدين',
        subtitle: 'الشكاوى والبلاغات والطلبات والاستفسارات والمقترحات والإطراءات',
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const TypeScreen()))),
      _ActionCard(icon: Icons.groups_outlined,
        title: 'دخول فريق المشروع',
        subtitle: 'التقارير والمحاضر والمتابعة وطلبات المخزون – للأعضاء المخولين فقط',
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const TeamPortalScreen()))),
      const SizedBox(height: 18),
      const Text('أنواع عمليات المستفيدين',
        style: TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 7),
      const Text('اختر نوع العملية التي ترغب في تقديمها.',
        style: TextStyle(color: muted)),
      const SizedBox(height: 14),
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


/// Project team workspace. It never accepts or stores a local password;
/// authorization must be supplied by the institutional identity provider.
class TeamPortalScreen extends StatelessWidget {
  const TeamPortalScreen({super.key});

  static const modules = <(IconData, String, String)>[
    (Icons.groups_outlined, 'الإدارة الميدانية', 'الحضور والغياب والأنشطة الميدانية'),
    (Icons.campaign_outlined, 'تقارير التوعية', 'تقارير الجلسات والأنشطة التوعوية'),
    (Icons.inventory_2_outlined, 'صناديق الشكاوى ومحاضر الفتح', 'توثيق فتح الصناديق والمحاضر والمرفقات'),
    (Icons.assessment_outlined, 'المتابعة والتقييم', 'تقارير المتابعة ونتائج الزيارات'),
    (Icons.inventory_outlined, 'طلبات المخزون', 'طلبات المواد والمستلزمات'),
    (Icons.assignment_return_outlined, 'المدخلات المعادة', 'متابعة الملاحظات والاستكمالات'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('نافذة فريق المشروع'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 1, title: 'مساحة عمل فريق المشروع',
        subtitle: 'نافذة مستقلة عن تقديم المستفيدين، مخصصة لأعضاء الفرق المخولين.'),
      const SizedBox(height: 14),
      _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تسجيل الدخول المؤسسي', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 7),
        const Text('يُمنح الوصول فقط بعد التحقق المؤسسي وتخصيص مشروع ومحاور ومدة صلاحية من مسؤول النظام. لا تُستخدم كلمات مرور محلية داخل التطبيق.',
          style: TextStyle(color: muted, height: 1.6)),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => _info(context, 'التحقق المؤسسي لم يُربط بعد. لم يتم إرسال أو حفظ أي بيانات دخول. يلزم تفعيل مزود الهوية وخدمة team/session في خادم الاختبار.'),
          style: _button(), icon: const Icon(Icons.lock_outline),
          label: const Text('التحقق المؤسسي (بانتظار الربط)'),
        ),
      ])),
      const SizedBox(height: 18),
      const Text('محاور فريق المشروع', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...modules.map((module) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: _ActionCard(icon: module.$1, title: module.$2, subtitle: module.$3,
          onTap: () => _info(context, 'هذا المحور يتطلب جلسة مؤسسية نشطة وصلاحية مخصصة للمشروع. لم يتم تفعيل الإدخال أو الحفظ قبل اعتماد التحقق من الخادم.')),
      )),
      const SizedBox(height: 8),
      const _Panel(child: Text('ضوابط الوصول: المشاريع والصلاحيات والمدة تُحمّل من الخادم فقط. تنتهي الصلاحية تلقائياً عند إنجاز المشروع أو انتهاء التكليف. تُرسل المدخلات إلى CHM-SFD للمراجعة، ولا تُرحّل تلقائياً إلى السجلات الرسمية.',
        style: TextStyle(color: ink, height: 1.7))),
    ]),
  );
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
        _Panel(child: Material(color: Colors.white, child: SwitchListTile(contentPadding: EdgeInsets.zero,
          value: anonymous, activeThumbColor: blue,
          title: const Text('تقديم البلاغ دون الإفصاح عن الهوية',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
          subtitle: const Text('هذا الخيار متاح للبلاغات فقط.',
            style: TextStyle(color: muted)),
          onChanged: (v) => setState(() => anonymous = v)))),
      ],
      if (!anonymous) ...[
        const SizedBox(height: 15), const _Label('الاسم', requiredField: true),
        TextField(controller: name, decoration: const InputDecoration(hintText: 'أدخل الاسم')),
        const SizedBox(height: 12), const _Label('الجنس', requiredField: true),
        DropdownButtonFormField<String>(initialValue: gender,
          decoration: const InputDecoration(hintText: 'اختر الجنس'),
          items: const [DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
            DropdownMenuItem(value: 'أنثى', child: Text('أنثى'))],
          onChanged: (v) => setState(() => gender = v)),
        const SizedBox(height: 12), const _Label('صفة مقدم العملية', requiredField: true),
        DropdownButtonFormField<String>(initialValue: role,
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
  static const _apiUrl = String.fromEnvironment('WASIL_API_BASE_URL');
  static const _apiToken = String.fromEnvironment('WASIL_API_TOKEN');
  static const _allowLocalHttp = bool.fromEnvironment('WASIL_ALLOW_INSECURE_LOCALHOST');
  final projectNumber = TextEditingController(), projectName = TextEditingController();
  final governorateName = TextEditingController(), districtName = TextEditingController(),
    subdistrictName = TextEditingController(), villageName = TextEditingController();
  late final WasilReferenceRepository? _repository;
  List<WasilReferenceItem> governorates = [], districts = [], subdistricts = [], villages = [];
  List<WasilProjectReference> projects = [];
  WasilReferenceItem? governorate, district, subdistrict, village;
  WasilProjectReference? selectedProject;
  bool loading = false;
  String? referenceError;

  @override
  void initState() {
    super.initState();
    final configured = _apiUrl.trim().isNotEmpty && _apiToken.trim().isNotEmpty;
    if (configured) {
      try {
        final uri = Uri.parse(_apiUrl);
        _repository = WasilReferenceRepository(config: WasilApiConfig(
          baseUri: uri, bearerToken: _apiToken,
          allowInsecureLocalhost: _allowLocalHttp,
        ));
        _loadGovernorates();
      } catch (error) {
        _repository = null;
        referenceError = 'إعدادات خدمة المراجع غير صحيحة: $error';
      }
    } else {
      _repository = null;
    }
  }

  @override
  void dispose() {
    projectNumber.dispose();
    projectName.dispose();
    governorateName.dispose(); districtName.dispose();
    subdistrictName.dispose(); villageName.dispose();
    _repository?.close();
    super.dispose();
  }

  Future<void> _loadGovernorates() async {
    final repository = _repository;
    if (repository == null) return;
    setState(() { loading = true; referenceError = null; });
    try {
      final values = await repository.governorates();
      if (!mounted) return;
      setState(() => governorates = values);
    } catch (_) {
      if (mounted) setState(() => referenceError = 'تعذر تحميل المحافظات من المرجع المركزي. تحقق من خدمة الاختبار والاتصال.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _refreshReferences() async {
    setState(() {
      governorate = null; district = null; subdistrict = null; village = null;
      districts = []; subdistricts = []; villages = []; projects = [];
      selectedProject = null; referenceError = null;
      projectNumber.clear(); projectName.clear();
    });
    await _loadGovernorates();
  }

  Future<void> _loadDistricts(WasilReferenceItem value) async {
    setState(() {
      governorate = value; district = null; subdistrict = null; village = null;
      districts = []; subdistricts = []; villages = []; projects = [];
      selectedProject = null; loading = true; referenceError = null;
    });
    try {
      final values = await _repository!.districts(value.id);
      if (mounted) setState(() => districts = values);
    } catch (_) {
      if (mounted) setState(() => referenceError = 'تعذر تحميل المديريات التابعة للمحافظة المحددة.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _loadSubdistricts(WasilReferenceItem value) async {
    setState(() {
      district = value; subdistrict = null; village = null;
      subdistricts = []; villages = []; projects = []; selectedProject = null;
      loading = true; referenceError = null;
    });
    try {
      final values = await _repository!.subdistricts(value.id);
      if (mounted) setState(() => subdistricts = values);
    } catch (_) {
      if (mounted) setState(() => referenceError = 'تعذر تحميل العزل التابعة للمديرية المحددة.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _loadVillages(WasilReferenceItem value) async {
    setState(() {
      subdistrict = value; village = null; villages = []; projects = [];
      selectedProject = null; loading = true; referenceError = null;
    });
    try {
      final values = await _repository!.villages(value.id);
      if (mounted) setState(() => villages = values);
    } catch (_) {
      if (mounted) setState(() => referenceError = 'تعذر تحميل القرى/الأحياء التابعة للعزلة المحددة.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _loadProjects(WasilReferenceItem value) async {
    setState(() {
      village = value; projects = []; selectedProject = null;
      loading = true; referenceError = null;
    });
    try {
      final values = await _repository!.projects(
        districtId: district!.id,
        subdistrictId: subdistrict!.id,
        villageId: value.id,
      );
      if (mounted) setState(() => projects = values);
    } catch (_) {
      if (mounted) setState(() => referenceError = 'تعذر تحميل المشاريع المطابقة للموقع المحدد.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  Widget _referenceDropdown({
    required String hint,
    required List<WasilReferenceItem> items,
    required WasilReferenceItem? value,
    required ValueChanged<WasilReferenceItem?>? onChanged,
  }) => DropdownButtonFormField<WasilReferenceItem>(
    value: value,
    isExpanded: true,
    decoration: InputDecoration(hintText: hint),
    items: items.map((item) => DropdownMenuItem(
      value: item, child: Text(item.name, overflow: TextOverflow.ellipsis),
    )).toList(),
    onChanged: loading ? null : onChanged,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('بيانات الموقع والمشروع'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 3, title: 'حدد موقع العملية', subtitle: 'تُستخدم بيانات الموقع لتصفية المشاريع وإظهار المشاريع المطابقة فقط.'),
      const SizedBox(height: 16),
      if (_repository == null) ...[
        const _Panel(child: Text(
          'بيانات الموقع مطلوبة. خدمة القوائم المرجعية المركزية غير مربوطة حالياً؛ لذلك أُظهرت حقول إدخال مؤقتة بدلاً من إخفاء بيانات الموقع. ستتحول إلى قوائم متتابعة قابلة للتحديث بعد إكمال مزامنة قاعدة المواقع.',
          style: TextStyle(color: muted, height: 1.7))),
        const _Label('المحافظة', requiredField: true),
        TextField(controller: governorateName, decoration: const InputDecoration(hintText: 'أدخل اسم المحافظة')),
        const SizedBox(height: 12),
        const _Label('المديرية', requiredField: true),
        TextField(controller: districtName, decoration: const InputDecoration(hintText: 'أدخل اسم المديرية')),
        const SizedBox(height: 12),
        const _Label('العزلة', requiredField: true),
        TextField(controller: subdistrictName, decoration: const InputDecoration(hintText: 'أدخل اسم العزلة')),
        const SizedBox(height: 12),
        const _Label('القرية/الحي', requiredField: true),
        TextField(controller: villageName, decoration: const InputDecoration(hintText: 'أدخل اسم القرية/الحي')),
      ] else ...[
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: loading ? null : _refreshReferences,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('تحديث بيانات المواقع'),
          ),
        ),
        if (referenceError != null)
          _Panel(child: Text(referenceError!, style: const TextStyle(color: Colors.red, height: 1.6))),
        if (loading) const LinearProgressIndicator(),
        const _Label('المحافظة', requiredField: true),
        _referenceDropdown(hint: 'اختر المحافظة', items: governorates, value: governorate,
          onChanged: (v) { if (v != null) _loadDistricts(v); }),
        const SizedBox(height: 12),
        const _Label('المديرية', requiredField: true),
        _referenceDropdown(hint: 'اختر المديرية', items: districts, value: district,
          onChanged: governorate == null ? null : (v) { if (v != null) _loadSubdistricts(v); }),
        const SizedBox(height: 12),
        const _Label('العزلة', requiredField: true),
        _referenceDropdown(hint: 'اختر العزلة', items: subdistricts, value: subdistrict,
          onChanged: district == null ? null : (v) { if (v != null) _loadVillages(v); }),
        const SizedBox(height: 12),
        const _Label('القرية/الحي', requiredField: true),
        _referenceDropdown(hint: 'اختر القرية/الحي', items: villages, value: village,
          onChanged: subdistrict == null ? null : (v) { if (v != null) _loadProjects(v); }),
      ],
      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 10),
      const Text('بيانات المشروع', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 7),
      const Text('بعد اختيار الموقع ستظهر المشاريع المرتبطة به فقط. يبقى اسم المشروع إلزامياً ويمكن إدخاله يدوياً إذا لم يظهر في القائمة.', style: TextStyle(color: muted, height: 1.6)),
      if (_repository != null && village != null) ...[
        const SizedBox(height: 12),
        const _Label('المشاريع المطابقة للموقع'),
        DropdownButtonFormField<WasilProjectReference>(
          value: selectedProject, isExpanded: true,
          decoration: const InputDecoration(hintText: 'اختر مشروعاً (اختياري)'),
          items: projects.map((p) => DropdownMenuItem(value: p,
            child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (value) => setState(() {
            selectedProject = value;
            if (value != null) {
              projectName.text = value.name;
              projectNumber.text = value.projectNumber ?? '';
            }
          }),
        ),
        if (projects.isEmpty && !loading)
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('لا توجد مشاريع مرجعية لهذا الموقع؛ يمكنك إدخال الاسم يدوياً.', style: TextStyle(color: muted, fontSize: 12))),
      ],
      const SizedBox(height: 14),
      const _Label('رقم المشروع'),
      TextField(controller: projectNumber, decoration: const InputDecoration(hintText: 'اختياري')),
      const SizedBox(height: 12),
      const _Label('اسم المشروع', requiredField: true),
      TextField(controller: projectName, decoration: const InputDecoration(hintText: 'أدخل اسم المشروع كاملاً')),
      const SizedBox(height: 20),
      FilledButton(onPressed: () {
        if (projectName.text.trim().isEmpty) { _info(context, 'اسم المشروع حقل إلزامي.'); return; }
        if (_repository == null && [governorateName, districtName, subdistrictName, villageName]
            .any((field) => field.text.trim().isEmpty)) {
          _info(context, 'يرجى استكمال المحافظة والمديرية والعزلة والقرية/الحي.'); return;
        }
        if (_repository != null && (governorate == null || district == null || subdistrict == null || village == null)) {
          _info(context, 'يرجى تحديد المحافظة والمديرية والعزلة والقرية/الحي من المرجع المركزي.'); return;
        }
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => DetailsScreen(
          kind: widget.kind, anonymous: widget.anonymous, name: widget.name,
          gender: widget.gender, role: widget.role, phone: widget.phone,
          extraPhone: widget.extraPhone, email: widget.email, against: widget.against,
          governorateId: governorate?.id, districtId: district?.id,
          subdistrictId: subdistrict?.id, villageId: village?.id,
          governorateName: governorate?.name ?? governorateName.text.trim(),
          districtName: district?.name ?? districtName.text.trim(),
          subdistrictName: subdistrict?.name ?? subdistrictName.text.trim(),
          villageName: village?.name ?? villageName.text.trim(),
          projectNumber: projectNumber.text.trim(), projectName: projectName.text.trim())));
      }, style: _button(), child: const Text('متابعة إلى تفاصيل العملية')),
      const SizedBox(height: 8),
      const Text('لا يتم إرسال أو حفظ بيانات فعلية في هذه النسخة التجريبية.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
    ]),
  );
}

class AttachmentPolicy {
  static const maxBytes = 10 * 1024 * 1024;
  static const allowedExtensions = {'pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'};

  static String? rejectionReason(PlatformFile file) {
    final extension = (file.extension ?? '').toLowerCase();
    if (!allowedExtensions.contains(extension)) return 'صيغة الملف غير مسموحة';
    if (file.size <= 0) return 'الملف فارغ';
    if (file.size > maxBytes) return 'حجم الملف يتجاوز 10 ميجابايت';
    return null;
  }

  static bool isDuplicate(PlatformFile candidate, Iterable<PlatformFile> existing) =>
      existing.any((item) => item.name == candidate.name && item.size == candidate.size);
}

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.gender, required this.role, required this.phone, required this.extraPhone,
    required this.email, required this.against, required this.projectNumber, required this.projectName,
    this.governorateId, this.districtId, this.subdistrictId, this.villageId,
    required this.governorateName, required this.districtName,
    required this.subdistrictName, required this.villageName});
  final OpKind kind; final bool anonymous;
  final String name, phone, extraPhone, email, against, projectNumber, projectName;
  final String? gender, role;
  final String? governorateId, districtId, subdistrictId, villageId;
  final String governorateName, districtName, subdistrictName, villageName;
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
      final result = await FilePicker.platform.pickFiles(allowMultiple: true, withData: true);
      if (result != null && mounted) {
        final rejected = <String>[];
        setState(() {
          for (final file in result.files) {
            if (AttachmentPolicy.rejectionReason(file) != null) {
              rejected.add(file.name);
              continue;
            }
            if (!AttachmentPolicy.isDuplicate(file, attachments)) {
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
      Text('المحافظة: ${widget.governorateName}', style: const TextStyle(color: ink)),
      Text('المديرية: ${widget.districtName}', style: const TextStyle(color: ink)),
      Text('العزلة: ${widget.subdistrictName}', style: const TextStyle(color: ink)),
      Text('القرية/الحي: ${widget.villageName}', style: const TextStyle(color: ink)),
    ])),
    const SizedBox(height: 13),
    _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('تحميل المرفقات', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 7),
      const Text('إرفاق ملف واحد على الأقل إلزامي. الصيغ المسموحة: PDF وJPG وJPEG وPNG وDOC وDOCX. الحد الأقصى 10 ميجابايت لكل ملف. يتم الاحتفاظ بالملفات على الجهاز حتى الإرسال إلى خدمة الاختبار المعتمدة.',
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
        projectNumber: widget.projectNumber, governorateId: widget.governorateId,
        districtId: widget.districtId, subdistrictId: widget.subdistrictId, villageId: widget.villageId,
        governorateName: widget.governorateName, districtName: widget.districtName,
        subdistrictName: widget.subdistrictName, villageName: widget.villageName,
        projectName: widget.projectName, subject: subject.text.trim(), summary: summary.text.trim(),
        additional: additional.text.trim(), attachments: List<PlatformFile>.unmodifiable(attachments))));
    }, style: _button(), child: const Text('مراجعة البيانات قبل الإرسال')),
    const SizedBox(height: 8),
    const Text('لن تُرسل البيانات إلا عند تهيئة خدمة الاختبار المعتمدة.', textAlign: TextAlign.center,
      style: TextStyle(color: muted, fontSize: 12)),
  ]));

}
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.kind, required this.anonymous, required this.name,
    required this.gender, required this.role, required this.phone, required this.extraPhone,
    required this.email, required this.against, required this.projectNumber,
    required this.projectName, required this.subject, required this.summary, required this.additional,
    this.governorateId, this.districtId, this.subdistrictId, this.villageId,
    required this.governorateName, required this.districtName,
    required this.subdistrictName, required this.villageName,
    required this.attachments});
  final OpKind kind;
  final bool anonymous;
  final String name, phone, extraPhone, email, against, projectNumber, projectName, subject, summary, additional;
  final String? gender, role;
  final String? governorateId, districtId, subdistrictId, villageId;
  final String governorateName, districtName, subdistrictName, villageName;
  final List<PlatformFile> attachments;

  @override State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  static const _apiUrl = String.fromEnvironment('WASIL_API_BASE_URL');
  static const _apiToken = String.fromEnvironment('WASIL_API_TOKEN');
  static const _allowLocalHttp = bool.fromEnvironment('WASIL_ALLOW_INSECURE_LOCALHOST');
  WasilApiIntakeRepository? _repository;
  bool sending = false;
  IntakeReceipt? receipt;
  String? sendError;

  @override
  void initState() {
    super.initState();
    if (_apiUrl.trim().isNotEmpty && _apiToken.trim().isNotEmpty) {
      try {
        _repository = WasilApiIntakeRepository(config: WasilApiConfig(
          baseUri: Uri.parse(_apiUrl),
          bearerToken: _apiToken,
          allowInsecureLocalhost: _allowLocalHttp,
        ));
      } catch (error) {
        sendError = 'إعدادات خدمة الإرسال غير صحيحة: $error';
      }
    }
  }

  @override
  void dispose() {
    _repository?.close();
    super.dispose();
  }

  IntakeOperationType get _operationType => switch (widget.kind) {
    OpKind.complaint => IntakeOperationType.complaint,
    OpKind.report => IntakeOperationType.report,
    OpKind.request => IntakeOperationType.request,
    OpKind.inquiry => IntakeOperationType.inquiry,
    OpKind.suggestion => IntakeOperationType.suggestion,
    OpKind.compliment => IntakeOperationType.compliment,
  };

  Future<void> _submit() async {
    final repository = _repository;
    if (repository == null) {
      setState(() => sendError = 'الإرسال غير مفعّل. لم يتم ضبط عنوان ورمز خدمة الاختبار المعتمدة.');
      return;
    }
    setState(() { sending = true; sendError = null; });
    try {
      final submission = IntakeSubmission(
        operationType: _operationType,
        anonymous: widget.anonymous,
        submitterName: widget.anonymous ? null : widget.name,
        gender: widget.anonymous ? null : widget.gender,
        submitterRole: widget.anonymous ? null : widget.role,
        phone: widget.anonymous ? null : widget.phone,
        extraPhone: widget.anonymous ? null : widget.extraPhone,
        email: widget.anonymous ? null : widget.email,
        personComplainedAgainst: widget.against.isEmpty ? null : widget.against,
        governorateId: widget.governorateId,
        districtId: widget.districtId,
        subdistrictId: widget.subdistrictId,
        villageId: widget.villageId,
        governorateName: widget.governorateName,
        districtName: widget.districtName,
        subdistrictName: widget.subdistrictName,
        villageName: widget.villageName,
        projectNumber: widget.projectNumber,
        projectName: widget.projectName,
        subject: widget.subject,
        summary: widget.summary,
        additionalDetails: widget.additional,
        attachments: widget.attachments.map(IntakeAttachment.fromPlatformFile).toList(growable: false),
      );
      final result = await repository.submit(submission);
      if (mounted) setState(() => receipt = result);
    } catch (error) {
      if (mounted) setState(() => sendError = error.toString());
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  String get _statusLabel {
    final value = receipt?.status;
    if (value == null) return '';
    return switch (value) {
      IntakeStatus.received => 'مستلمة',
      IntakeStatus.underReview => 'قيد المراجعة',
      IntakeStatus.returnedForCompletion => 'معادة لاستكمال البيانات',
      IntakeStatus.rejected => 'مرفوضة',
      IntakeStatus.promoted => 'تم ترحيلها',
      IntakeStatus.draft => 'مسودة',
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _bar('مراجعة العملية'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _StepTitle(step: 5, title: 'راجع بياناتك', subtitle: 'تأكد من صحة المعلومات والمرفقات قبل الإرسال.'),
      const SizedBox(height: 16),
      _ReviewSection(title: 'نوع العملية', rows: {'النوع': widget.kind.label}),
      _ReviewSection(title: 'مقدم العملية', rows: {
        'طريقة التقديم': widget.anonymous ? 'بلاغ دون الإفصاح عن الهوية' : 'ببيانات مقدم العملية',
        if (!widget.anonymous && widget.name.isNotEmpty) 'الاسم': widget.name,
        if (!widget.anonymous && widget.gender != null) 'الجنس': widget.gender!,
        if (!widget.anonymous && widget.role != null) 'الصفة': widget.role!,
        if (!widget.anonymous && widget.phone.isNotEmpty) 'الهاتف': widget.phone,
        if (!widget.anonymous && widget.extraPhone.isNotEmpty) 'هاتف إضافي': widget.extraPhone,
        if (!widget.anonymous && widget.email.isNotEmpty) 'البريد الإلكتروني': widget.email,
        if (widget.against.isNotEmpty) 'الشخص المشتكى ضده': widget.against,
      }),
      _ReviewSection(title: 'بيانات المشروع', rows: {
        'اسم المشروع': widget.projectName,
        if (widget.projectNumber.isNotEmpty) 'رقم المشروع': widget.projectNumber,
        'الموقع': [widget.governorateId, widget.districtId, widget.subdistrictId, widget.villageId].every((v) => v != null) ? 'تم تحديد الموقع من المرجع المركزي' : 'لم يتم تحديد مرجع جغرافي',
      }),
      _ReviewSection(title: 'تفاصيل العملية', rows: {
        'الموضوع': widget.subject,
        'الملخص': widget.summary,
        if (widget.additional.isNotEmpty) 'بيانات إضافية': widget.additional,
      }),
      _ReviewSection(title: 'المرفقات المختارة', rows: {
        'عدد الملفات': '${widget.attachments.length}',
        'الأسماء': widget.attachments.map((f) => f.name).join('، '),
      }),
      const SizedBox(height: 12),
      if (receipt != null)
        _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('تم استلام العملية من خدمة الاختبار', style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('رقم الاستلام: ${receipt!.referenceNumber}', style: const TextStyle(color: ink)),
          Text('الحالة: $_statusLabel', style: const TextStyle(color: ink)),
          Text('وقت الاستلام: ${receipt!.receivedAt.toLocal()}', style: const TextStyle(color: ink)),
          const SizedBox(height: 6),
          const Text('هذا إيصال من بوابة الاختبار فقط، ولا يعني ترحيل العملية إلى السجلات الرسمية في CHM-SFD.', style: TextStyle(color: muted, height: 1.6)),
        ]))
      else
        _Panel(child: Text(
          _repository == null
            ? 'الإرسال غير مفعّل حالياً. لن تُرسل بياناتك أو مرفقاتك قبل ضبط خدمة اختبار معتمدة.'
            : 'سيتم رفع المرفقات إلى خدمة الاختبار أولاً، ثم إرسال العملية للحصول على رقم استلام. لن يتم ترحيلها تلقائياً إلى السجلات الرسمية.',
          style: const TextStyle(color: ink, height: 1.7))),
      if (sendError != null) ...[
        const SizedBox(height: 10),
        _Panel(child: Text(sendError!, style: const TextStyle(color: Colors.red, height: 1.6))),
      ],
      const SizedBox(height: 18),
      if (receipt == null)
        FilledButton(
          onPressed: (sending || _repository == null) ? null : _submit,
          style: _button(),
          child: sending
            ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                SizedBox(width: 10), Text('جارٍ الإرسال...')
              ])
            : Text(_repository == null ? 'الإرسال غير متاح حالياً' : 'إرسال إلى خدمة الاختبار'),
        )
      else
        OutlinedButton.icon(
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          icon: const Icon(Icons.home_outlined),
          label: const Text('العودة إلى الرئيسية'),
        ),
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
  @override Widget build(BuildContext context) => Material(color: Colors.transparent, borderRadius: BorderRadius.circular(15),
    child: InkWell(borderRadius: BorderRadius.circular(15), onTap: onTap,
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
      ]))));
}
