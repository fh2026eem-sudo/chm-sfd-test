import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:file_picker/file_picker.dart';
import 'package:wasil_app/main.dart';

Future<void> pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome screen shows the approved welcome content', (tester) async {
    await tester.pumpWidget(const WasilApp());
    await tester.pumpAndSettle();
    expect(find.text('مرحباً بك في واصل'), findsOneWidget);
    expect(find.text('الصندوق الاجتماعي للتنمية'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('operation type screen lists all six operation types', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TypeScreen()));
    await tester.pumpAndSettle();
    for (final label in ['شكوى', 'بلاغ', 'طلب', 'استفسار', 'مقترح', 'إطراء']) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('anonymous option is available for reports only', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SubmitterScreen(kind: OpKind.report)));
    await tester.pumpAndSettle();
    expect(find.text('بيانات مقدم بلاغ'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('تقديم البلاغ دون الإفصاح عن الهوية'), findsOneWidget);
  });

  testWidgets('project name is required before continuing to operation details', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('بلاغ').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -650));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة إلى بيانات العملية'));
    await tester.pumpAndSettle();
    expect(find.text('بيانات الموقع والمشروع'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة إلى تفاصيل العملية'));
    await tester.pumpAndSettle();
    expect(find.text('اسم المشروع حقل إلزامي.'), findsOneWidget);
  });

  testWidgets('home screen exposes all six direct operation shortcuts', (tester) async {
    await pumpHome(tester);
    for (final label in ['شكوى', 'بلاغ', 'طلب', 'استفسار', 'مقترح', 'إطراء']) {
      expect(find.text(label), findsWidgets);
    }
    await tester.tap(find.text('شكوى').first);
    await tester.pumpAndSettle();
    expect(find.text('بيانات مقدم شكوى'), findsOneWidget);
  });

  testWidgets('anonymous identity switch is not offered for complaints', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('شكوى').first);
    await tester.pumpAndSettle();
    expect(find.text('تقديم البلاغ دون الإفصاح عن الهوية'), findsNothing);
    expect(find.text('الاسم'), findsOneWidget);
  });

  testWidgets('identified submission requires name, gender and submitter role', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('شكوى').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -650));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة إلى بيانات العملية'));
    await tester.pumpAndSettle();
    expect(find.text('يرجى استكمال الاسم والجنس وصفة مقدم العملية.'), findsOneWidget);
  });

  testWidgets('submitter role options match the approved list', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('شكوى').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -350));
    await tester.pumpAndSettle();
    final roleField = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(roleField);
    await tester.pumpAndSettle();
    await tester.tap(roleField);
    await tester.pumpAndSettle();
    for (final role in ['مستفيد','مورد','مقاول','استشاري','فني مقيم','أخرى']) {
      expect(find.text(role), findsWidgets);
    }
  });

  testWidgets('home screen exposes the separate project team workspace', (tester) async {
    await pumpHome(tester);
    final teamEntry = find.text('دخول فريق المشروع');
    expect(teamEntry, findsOneWidget);
    await tester.ensureVisible(teamEntry);
    await tester.tap(teamEntry);
    await tester.pumpAndSettle();
    expect(find.text('نافذة فريق المشروع'), findsOneWidget);
    expect(find.text('محاور فريق المشروع'), findsOneWidget);
  });

  testWidgets('location screen keeps all four geographic fields visible without API setup', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LocationProjectScreen(
      kind: OpKind.complaint, anonymous: false, name: 'اختبار',
      gender: 'ذكر', role: 'مستفيد', phone: '777777777',
      extraPhone: '', email: '', against: '',
    )));
    await tester.pumpAndSettle();
    for (final label in ['المحافظة', 'المديرية', 'العزلة', 'القرية/الحي']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  test('attachment policy accepts supported files within the size limit', () {
    expect(AttachmentPolicy.rejectionReason(PlatformFile(name: 'evidence.pdf', size: 1024)), isNull);
    expect(AttachmentPolicy.rejectionReason(PlatformFile(name: 'photo.JPG', size: 1024)), isNull);
  });

  test('attachment policy rejects unsupported, empty and oversized files', () {
    expect(AttachmentPolicy.rejectionReason(PlatformFile(name: 'script.exe', size: 1024)), isNotNull);
    expect(AttachmentPolicy.rejectionReason(PlatformFile(name: 'empty.pdf', size: 0)), isNotNull);
    expect(AttachmentPolicy.rejectionReason(PlatformFile(name: 'large.pdf', size: AttachmentPolicy.maxBytes + 1)), isNotNull);
  });

  test('attachment policy detects duplicate name and size', () {
    final existing = [PlatformFile(name: 'evidence.pdf', size: 100)];
    expect(AttachmentPolicy.isDuplicate(PlatformFile(name: 'evidence.pdf', size: 100), existing), isTrue);
    expect(AttachmentPolicy.isDuplicate(PlatformFile(name: 'evidence.pdf', size: 101), existing), isFalse);
  });

  testWidgets('review screen keeps real submission disabled without test API configuration', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ReviewScreen(
      kind: OpKind.report,
      anonymous: true,
      name: '',
      gender: null,
      role: null,
      phone: '',
      extraPhone: '',
      email: '',
      against: '',
      projectNumber: '',
      projectName: 'مشروع اختبار',
      subject: 'موضوع اختبار',
      summary: 'ملخص اختبار',
      additional: '',
      attachments: [PlatformFile(name: 'evidence.pdf', size: 128)],
    )));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();

    final sendButtonFinder = find.ancestor(
      of: find.text('الإرسال غير متاح حالياً'),
      matching: find.byType(FilledButton),
    );
    expect(sendButtonFinder, findsOneWidget);
    final sendButton = tester.widget<FilledButton>(sendButtonFinder);
    expect(sendButton.onPressed, isNull);
  });

}
