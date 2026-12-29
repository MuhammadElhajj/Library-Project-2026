// اختبار مسار الزائر دون خادم
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_mobile/main.dart';
import 'package:library_mobile/models/book.dart';

void main() {
  test(
      'decimal price',
      () => expect(
          Book.from({
            'id': 1,
            'category_id': 1,
            'title': 'T',
            'author': 'A',
            'price': '15.50',
            'quantity': 3
          }).price,
          15.5));
  testWidgets('guest draft', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('دخول كزائر'));
    await tester.tap(find.text('دخول كزائر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أرض زيكولا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة للاستعارة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('15.50'), findsWidgets);
    expect(find.text('تحديد موعد الإرجاع'), findsOneWidget);
  });
}
