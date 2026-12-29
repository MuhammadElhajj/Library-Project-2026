// نقطة البداية واستعادة الجلسة وتغيير لغة التطبيق
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'config/settings.dart';
import 'services/api.dart';
import 'theme/colors.dart';
import 'screens/auth.dart';
import 'screens/library.dart';

void main() => runApp(const LibraryApp());

class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key});
  @override
  State<LibraryApp> createState() => _App();
}

class _App extends State<LibraryApp> {
  Map? user;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Api.resume().then(change);
  }

  void change(Map? u) {
    if (mounted)
      setState(() {
        user = u;
        loading = false;
      });
  }

  void language() => setState(() => english = !english);
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'Borrow Me',
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: Locale(english ? 'en' : 'ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : user == null
              ? Auth(change, language)
              : Library(user!, () => change(null), language));
}
