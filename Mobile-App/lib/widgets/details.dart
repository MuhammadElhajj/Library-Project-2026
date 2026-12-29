// تحديد الكمية ضمن مخزون الكتاب قبل إضافته للمسودة
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/colors.dart';
import '../config/settings.dart';

Future<int?> details(BuildContext context, Book b, int current) {
  int count = current;
  return showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(b.title,
                        style: const TextStyle(
                            fontSize: 23, fontWeight: FontWeight.bold)),
                    Text(b.author, style: const TextStyle(color: muted)),
                    const SizedBox(height: 18),
                    Text(b.description),
                    const Divider(height: 36),
                    Row(children: [
                      Text(b.price.toStringAsFixed(2)),
                      const Spacer(),
                      IconButton(
                          onPressed:
                              count > 1 ? () => update(() => count--) : null,
                          icon: const Icon(Icons.remove_circle_outline)),
                      Text('$count'),
                      IconButton(
                          onPressed: count < b.qty
                              ? () => update(() => count++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline))
                    ]),
                    const SizedBox(height: 14),
                    FilledButton(
                        onPressed:
                            b.qty == 0 ? null : () => Navigator.pop(ctx, count),
                        child: Text(b.qty == 0
                            ? t('غير متوفر', 'Unavailable')
                            : t('إضافة للاستعارة', 'Add to loans')))
                  ]))));
}
