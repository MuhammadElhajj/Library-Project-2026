import 'dart:convert';
// اختبار مسار الزائر دون خادم
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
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
    await http.runWithClient(() async {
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
    },
        () => MockClient((request) async => http.Response.bytes(
            utf8.encode(request.url.path.endsWith('/books')
                ? '[{"id":1,"category_id":1,"title":"أرض زيكولا","author":"A","quantity":2,"price":"15.50"}]'
                : '[{"id":1,"name":"روايات"}]'),
            200)));
  });
}
