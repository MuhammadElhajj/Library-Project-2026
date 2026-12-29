// الكتب والتصنيفات متاحة للزائر والمستعير من نفس المصدر
import 'api.dart';
import '../models/book.dart';

Future<({List<Book> books, Map<int, String> categories})> fetchCatalog() async {
  final data =
      await Future.wait([Api.request('/books'), Api.request('/categories')]);
  return (
    books: <Book>[for (final b in data[0]) Book.from(b)],
    categories: <int, String>{for (final c in data[1]) c['id']: c['name']}
  );
}
