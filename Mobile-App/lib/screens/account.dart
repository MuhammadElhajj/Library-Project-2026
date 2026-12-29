// بيانات الملف الشخصي كما ترجع من الخادم
import 'package:flutter/material.dart';
import '../config/settings.dart';
import '../theme/colors.dart';
import '../widgets/option.dart';

class Account extends StatelessWidget {
  final Map user;
  final VoidCallback language, exit;
  const Account(this.user, this.language, this.exit, {super.key});
  @override
  Widget build(BuildContext context) {
    final guest = user['guest'] == true;
    return ListView(padding: const EdgeInsets.all(20), children: [
      ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
              radius: 28,
              backgroundColor: card,
              child: Icon(Icons.person, color: blue, size: 30)),
          title: Text(user['name'] ?? t('زائر', 'Guest'),
              style:
                  const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          subtitle: guest ? null : Text(user['phone'])),
      Container(
          margin: const EdgeInsets.symmetric(vertical: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              border: Border.all(color: line),
              borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            const Icon(Icons.account_balance_wallet_outlined, color: blue),
            const SizedBox(width: 10),
            Text(t('الرصيد', 'Balance')),
            const Spacer(),
            Text(guest
                ? '—'
                : priceLabel(num.parse(user['wallet_balance'].toString())))
          ])),
      Text(t('تفضيلاتي', 'Preferences'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Option(
          Icons.language,
          t('لغة التطبيق', 'App language'),
          t('العربية · تغيير إلى الإنجليزية', 'English · Switch to Arabic'),
          language),
      Option(
          Icons.logout,
          guest ? t('تسجيل الدخول', 'Sign in') : t('تسجيل الخروج', 'Sign out'),
          t('العودة إلى صفحة الدخول', 'Return to sign in'),
          exit)
    ]);
  }
}
