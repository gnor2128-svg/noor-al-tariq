import 'package:athkari_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Displays Surah Ali Imran 189 and bottom nav tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AthkariApp());

    expect(find.text('سورة آل عمران: ١٨٩'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('السابق'), findsOneWidget);
    expect(find.text('التفسير'), findsOneWidget);
    expect(find.text('تم'), findsOneWidget);
    expect(find.text('أذكاري'), findsOneWidget);
    expect(find.text('رسائل أذكاري'), findsOneWidget);
    expect(find.text('قرآن'), findsOneWidget);
    expect(find.text('أذكار المسلم'), findsOneWidget);
    expect(find.text('المزيد'), findsOneWidget);
  });
}
