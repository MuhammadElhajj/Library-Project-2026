// بطاقة تعرض بيانات الكتاب وتترك معالجة النقر لشاشة المكتبة
import 'package:flutter/material.dart';
import '../config/settings.dart';
import '../models/book.dart';
import '../theme/colors.dart';

class BookTile extends StatelessWidget {
  final Book b;
  final String category;
  final VoidCallback onTap;
  const BookTile(this.b, this.category, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(20)),
      child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          leading: const Icon(Icons.menu_book_rounded, color: blue),
          title: Text(b.title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          subtitle: Text([b.author, category].join(' · '),
              style: const TextStyle(color: muted)),
          trailing:
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(priceLabel(b.price),
                style: const TextStyle(
                    color: Color(0xff91a6ff), fontWeight: FontWeight.bold)),
            Text(t('المتاح: ', 'Stock: ') + b.qty.toString(),
                style: TextStyle(color: b.qty == 0 ? red : muted))
          ]),
          onTap: onTap));
}
