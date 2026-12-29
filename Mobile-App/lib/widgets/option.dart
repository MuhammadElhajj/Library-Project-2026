// سطر حساب بأيقونة وعنوان ووصف وسهم يتبع اتجاه اللغة
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class Option extends StatelessWidget {
  final IconData icon;
  final String title, description;
  final VoidCallback tap;
  const Option(this.icon, this.title, this.description, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(description, style: const TextStyle(color: muted)),
      trailing: const Icon(Icons.chevron_right),
      onTap: tap);
}
