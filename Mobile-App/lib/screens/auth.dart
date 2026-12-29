// الدخول والتسجيل في شاشة واحدة مع مسار مستقل للزائر
import 'package:flutter/material.dart';
import '../services/api.dart';
import '../config/settings.dart';
import '../theme/colors.dart';

class Auth extends StatefulWidget {
  final ValueChanged<Map> enter;
  final VoidCallback language;
  const Auth(this.enter, this.language, {super.key});
  @override
  State<Auth> createState() => _Auth();
}

class _Auth extends State<Auth> {
  bool register = false, busy = false, hide = true;
  String name = '', phone = '', password = '', error = '';
  Future<void> submit() async {
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final user = await Api.sign(register ? '/register' : '/login', {
        'phone': phone.trim(),
        'password': password,
        if (register) 'name': name.trim()
      });
      if (mounted) widget.enter(user);
    } catch (e) {
      if (mounted)
        setState(() => error = e.toString().startsWith('Exception:')
            ? e.toString().substring(11)
            : t('تعذر الاتصال. راجع عنوان الخادم.',
                'Check your server address.'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // تغيير عنوان الخادم للاختبار على هاتف داخل الشبكة
  Future<void> server() async {
    final field = TextEditingController(text: Api.url);
    final result = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text(t('عنوان الخادم', 'API URL')),
                content: TextField(
                    controller: field, textDirection: TextDirection.ltr),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, field.text.trim()),
                      child: Text(t('حفظ', 'Save')))
                ]));
    if (result == null) return;
    final uri = Uri.tryParse(result);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      setState(() => error = t('عنوان غير صالح', 'Invalid URL'));
      return;
    }
    Api.token = '';
    Api.url = result.replaceFirst(RegExp(r'/+$'), '');
    try {
      await Api.storage.write(key: 'server', value: Api.url);
    } catch (_) {
      if (mounted)
        setState(() => error = t('تغيّر العنوان لهذه الجلسة فقط',
            'Address changed for this session only'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = register
        ? t('إنشاء حساب', 'Create account')
        : t('تسجيل الدخول', 'Sign in');
    return Scaffold(
        appBar: AppBar(
            leading: IconButton(
                onPressed: busy ? null : server,
                icon: const Icon(Icons.settings_outlined),
                tooltip: t('الخادم', 'Server')),
            actions: [
              TextButton(
                  onPressed: widget.language,
                  child:
                      Text(t('EN', 'عربي'), style: const TextStyle(color: ink)))
            ],
            title: Text(title)),
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const CircleAvatar(
                                  radius: 40,
                                  backgroundColor: card,
                                  child: Icon(Icons.auto_stories_outlined,
                                      size: 43, color: blue)),
                              const SizedBox(height: 12),
                              Text(t('رِفّ', 'Riff'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 32)),
                              const SizedBox(height: 30),
                              if (register) ...[
                                TextField(
                                    key: const ValueKey('name'),
                                    onChanged: (v) => setState(() => name = v),
                                    decoration: InputDecoration(
                                        prefixIcon:
                                            const Icon(Icons.person_outline),
                                        hintText: t('الاسم', 'Name'))),
                                const SizedBox(height: 14)
                              ],
                              TextField(
                                  key: const ValueKey('phone'),
                                  keyboardType: TextInputType.phone,
                                  onChanged: (v) => setState(() => phone = v),
                                  decoration: InputDecoration(
                                      prefixIcon:
                                          const Icon(Icons.phone_outlined),
                                      hintText: t('رقم الهاتف', 'Phone'))),
                              const SizedBox(height: 14),
                              TextField(
                                  key: const ValueKey('pass'),
                                  obscureText: hide,
                                  onChanged: (v) =>
                                      setState(() => password = v),
                                  decoration: InputDecoration(
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      hintText: t('كلمة المرور', 'Password'),
                                      suffixIcon: IconButton(
                                          onPressed: () =>
                                              setState(() => hide = !hide),
                                          icon: Icon(hide
                                              ? Icons.visibility_outlined
                                              : Icons
                                                  .visibility_off_outlined)))),
                              if (error != '')
                                Text(error, style: const TextStyle(color: red)),
                              const SizedBox(height: 22),
                              FilledButton(
                                  onPressed: busy ||
                                          phone.trim().isEmpty ||
                                          password.isEmpty ||
                                          (register && name.trim().isEmpty)
                                      ? null
                                      : submit,
                                  child: Text(busy
                                      ? '…'
                                      : register
                                          ? t('إنشاء الحساب', 'Register')
                                          : t('دخول', 'Continue'))),
                              TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => setState(() {
                                            register = !register;
                                            error = '';
                                            name = '';
                                          }),
                                  child: Text(
                                      register
                                          ? t('عندي حساب', 'Already registered')
                                          : t('إنشاء حساب جديد',
                                              'Create account'),
                                      style: const TextStyle(
                                          color: Color(0xff829bff)))),
                              OutlinedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => widget.enter({'demo': true}),
                                  icon: const Icon(Icons.person_outline,
                                      color: blue),
                                  label: Text(
                                      t('دخول كزائر', 'Continue as guest'))),
                              const SizedBox(height: 10),
                              Text(
                                  t('معاينة ببيانات تجريبية دون حساب',
                                      'Preview sample data without an account'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: muted, fontSize: 12))
                            ]))))));
  }
}
