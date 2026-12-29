// تحويل السعر القادم كنص أو رقم إلى قيمة حسابية
class Book {
  final int id, category, qty;
  final String title, author, description;
  final double price;
  const Book(this.id, this.category, this.title, this.author, this.qty,
      this.price, this.description);
  factory Book.from(Map m) => Book(
      m['id'],
      m['category_id'],
      m['title'],
      m['author'],
      m['quantity'],
      double.parse(m['price'].toString()),
      m['description'] ?? '');
}

class Selection {
  Book book;
  int count;
  DateTime? date;
  Selection(this.book, this.count);
}
