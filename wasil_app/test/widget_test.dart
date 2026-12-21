import 'package:flutter_test/flutter_test.dart';
import 'package:wasil_app/main.dart';

void main() {
  testWidgets('welcome screen opens the public home screen', (tester) async {
    await tester.pumpWidget(const WasilApp());
    expect(find.text('مرحباً بك في واصل'), findsOneWidget);
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.text('تقديم عملية جديدة'), findsOneWidget);
  });

  testWidgets('operation type screen lists all six operation types', (tester) async {
    await tester.pumpWidget(const WasilApp());
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقديم عملية جديدة'));
    await tester.pumpAndSettle();
    for (final label in ['شكوى', 'بلاغ', 'طلب', 'استفسار', 'مقترح', 'إطراء']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('anonymous option is available for reports only', (tester) async {
    await tester.pumpWidget(const WasilApp());
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقديم عملية جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بلاغ').first);
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('تقديم البلاغ دون الإفصاح عن الهوية'), findsOneWidget);
    expect(find.text('الشخص المشتكى ضده'), findsOneWidget);
  });

  testWidgets('project name is required before continuing to operation details', (tester) async {
    await tester.pumpWidget(const WasilApp());
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقديم عملية جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شكوى').first);
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'مقدم تجريبي');
    await tester.tap(find.text('ذكر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذكر').last);
    await tester.tap(find.text('صفة مقدم العملية').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مستفيد').last);
    await tester.enterText(find.byType(TextField).at(1), '777123456');
    await tester.tap(find.text('متابعة إلى بيانات العملية'));
    await tester.pumpAndSettle();

    expect(find.text('اسم المشروع حقل إلزامي.'), findsOneWidget);
  });
}
