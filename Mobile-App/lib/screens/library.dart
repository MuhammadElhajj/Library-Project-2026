// الفهرس والتنقل بين المكتبة والاستعارات والحساب
import 'package:flutter/material.dart';
import '../widgets/book_tile.dart';
import '../services/catalog.dart';
import '../config/settings.dart';
import '../services/api.dart';
import '../theme/colors.dart';
import '../models/book.dart';
import '../widgets/details.dart';
import 'account.dart';
import 'loans.dart';

class Library extends StatefulWidget {
  final Map user;
  final VoidCallback exit, language;
  const Library(this.user, this.exit, this.language, {super.key});
  @override
  State<Library> createState() => _Library();
}

class _Library extends State<Library> {
  bool get guest => widget.user['guest'] == true;
  List<Book> books = [];
  Map<int, String> cats = {};
  final cart = <int, Selection>{};
  int page = 0, category = 0;
  String query = '';
  bool loading = false, failed = false;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  // تحميل القائمة كاملة والبحث محلياً لأن الخادم يعيد كل النتائج
  Future<void> load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final data = await fetchCatalog();
      books = data.books;
      cats = data.categories;
      if (!cats.containsKey(category)) category = 0;
// عند تحديث المخزون نحذف غير المتاح ونخفض الكميات الزائدة
      cart.removeWhere((id, s) => !books.any((b) => b.id == id && b.qty > 0));
      for (final s in cart.values) {
        s.book = books.firstWhere((b) => b.id == s.book.id);
        if (s.count > s.book.qty) s.count = s.book.qty;
      }
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> exit() async {
    if (!guest) {
      try {
        await Api.logout();
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(t('تعذر تأكيد الخروج على الخادم',
                  'Server logout unconfirmed'))));
      }
    }
    widget.exit();
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      t('المكتبة', 'Library'),
      t('استعاراتي', 'Loans'),
      t('حسابي', 'Account')
    ];
    return Scaffold(
        appBar: AppBar(
            title: Text(titles[page]),
            leading: page == 0
                ? IconButton(
                    onPressed: () => setState(() => page = 2),
                    icon: const Icon(Icons.person_outline, color: blue))
                : null,
            actions: [
              if (page == 0)
                IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: loading ? null : load)
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: page == 2
                        ? Account(widget.user, widget.language, exit)
                        : page == 1
                            ? Loans(cart, () => setState(() {}))
                            : catalog()))),
        bottomNavigationBar: NavigationBar(
            backgroundColor: bg,
            indicatorColor: Colors.transparent,
            selectedIndex: page,
            onDestinationSelected: (i) => setState(() => page = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.auto_stories_outlined),
                  label: titles[0]),
              NavigationDestination(
                  icon: Badge.count(
                      count: cart.length,
                      isLabelVisible: cart.isNotEmpty,
                      child: const Icon(Icons.bookmarks_outlined)),
                  label: titles[1]),
              NavigationDestination(
                  icon: const Icon(Icons.person_outline), label: titles[2])
            ]));
  }

  Widget catalog() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (failed)
      return Center(
          child: OutlinedButton(
              onPressed: load,
              child: Text(t('تعذر الاتصال بالمكتبة · أعد المحاولة',
                  'Load failed · Retry'))));
    // مطابقة البحث مع العنوان والمؤلف والتصنيف معاً
    final visible = books
        .where((b) =>
            (category == 0 || b.category == category) &&
            [b.title, b.author, cats[b.category] ?? '']
                .any((s) => s.toLowerCase().contains(query)))
        .toList();
    return RefreshIndicator(
        onRefresh: load,
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              TextField(
                  controller: search,
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                  decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: t('ابحث باسم الكتاب أو المؤلف أو التصنيف',
                          'Title, author or category'))),
              const SizedBox(height: 12),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final c in {0: t('الكل', 'All'), ...cats}.entries)
                      Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                              showCheckmark: false,
                              selectedColor: blue,
                              side: const BorderSide(color: line),
                              label: Text(c.value),
                              selected: category == c.key,
                              onSelected: (_) =>
                                  setState(() => category = c.key)))
                  ])),
              const SizedBox(height: 16),
              if (visible.isEmpty)
                Center(child: Text(t('لا توجد كتب', 'No books'))),
              for (final b in visible)
                BookTile(b, cats[b.category] ?? '', () async {
                  final count =
                      await details(context, b, cart[b.id]?.count ?? 1);
                  if (count != null && mounted)
                    setState(() {
                      cart[b.id] = Selection(b, count);
                      page = 1;
                    });
                })
            ]));
  }
}
