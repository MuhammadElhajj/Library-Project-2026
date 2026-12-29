// مسودة محلية دون إرسال أو تغيير المخزون
import 'package:flutter/material.dart';
import '../config/settings.dart';
import '../theme/colors.dart';
import '../models/book.dart';

class Loans extends StatelessWidget {
  final Map<int, Selection> cart;
  final VoidCallback update;
  final bool demo;
  const Loans(this.cart, this.update, this.demo, {super.key});
  @override
  Widget build(BuildContext context) {
    final total =
        cart.values.fold<double>(0, (sum, s) => sum + s.book.price * s.count);
    return DefaultTabController(
        length: 3,
        child: Column(children: [
          TabBar(labelColor: ink, tabs: [
            Tab(text: t('المسودة', 'Draft')),
            Tab(text: t('الحالية', 'Current')),
            Tab(text: t('السابقة', 'Past'))
          ]),
          Expanded(
              child: TabBarView(children: [
            ListView(padding: const EdgeInsets.all(18), children: [
              if (cart.isEmpty)
                Text(t('اختر كتاباً من المكتبة أولاً', 'Choose a book first')),
              for (final s in cart.values) ...[
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.book.title),
                    subtitle: Text((s.book.price * s.count).toStringAsFixed(2)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          onPressed: () {
                            if (--s.count == 0) cart.remove(s.book.id);
                            update();
                          },
                          icon: Icon(s.count == 1
                              ? Icons.delete_outline
                              : Icons.remove)),
                      Text(s.count.toString()),
                      IconButton(
                          onPressed: s.count < s.book.qty
                              ? () {
                                  s.count++;
                                  update();
                                }
                              : null,
                          icon: const Icon(Icons.add))
                    ])),
                OutlinedButton.icon(
                    icon: const Icon(Icons.event_outlined, color: blue),
                    onPressed: () async {
                      final now = DateTime.now();
                      final d = await showDatePicker(
                          context: context,
                          firstDate: now.add(const Duration(days: 1)),
                          lastDate: DateTime(now.year + 5),
                          initialDate: s.date);
                      if (d != null && context.mounted) {
                        s.date = d;
                        update();
                      }
                    },
                    label: Text(s.date == null
                        ? t('تحديد موعد الإرجاع', 'Choose return date')
                        : s.date.toString().split(' ').first)),
                const Divider(height: 30)
              ],
              if (cart.isNotEmpty) ...[
                TextField(
                    enabled: false,
                    decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        hintText: t('عنوان التسليم', 'Delivery address'))),
                const SizedBox(height: 14),
                TextField(
                    enabled: false,
                    decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.payments_outlined),
                        hintText: t('معلومات الدفع', 'Payment details'))),
                const SizedBox(height: 22),
                Text(t('المجموع   ', 'Total   ') + total.toStringAsFixed(2),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 18),
                FilledButton(
                    onPressed: null,
                    child: Text(t('تأكيد الاستعارة', 'Confirm loan')))
              ],
              const SizedBox(height: 14),
              Text(
                  t('المسودة مؤقتة. الإرسال والدفع بانتظار استكمال الخادم.',
                      'Temporary draft. Sending and payment await server support.'),
                  style: const TextStyle(color: muted))
            ]),
            for (final past in [false, true])
              Center(
                  child: Text(demo
                      ? (past
                          ? t('مثال تجريبي · عالم صوفي · مستلمة',
                              'Sample · Sophie’s World · Delivered')
                          : t('مثال تجريبي · أرض زيكولا · قيد التحضير',
                              'Sample · Zikola · Preparing'))
                      : t('عرض الطلبات غير متاح حالياً',
                          'Order history unavailable')))
          ]))
        ]));
  }
}
