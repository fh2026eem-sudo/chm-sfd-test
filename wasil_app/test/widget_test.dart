import 'package:flutter_test/flutter_test.dart';
import 'package:wasil_app/main.dart';

void main() {
  testWidgets('welcome screen renders Arabic greeting and start action',
      (tester) async {
    await tester.pumpWidget(const WasilApp());

    expect(find.text('مرحباً بك في واصل'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);
    expect(find.text('الصندوق الاجتماعي للتنمية'), findsOneWidget);
  });
}
