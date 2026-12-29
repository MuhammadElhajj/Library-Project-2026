// توكن Sanctum محفوظ محلياً ويُستخدم فقط مع الخادم المحدد
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/settings.dart';

class UserMessage implements Exception {
  final String text;
  UserMessage(this.text);
}

class Api {
  static const storage = FlutterSecureStorage();
  static String url = apiUrl, token = '';
  static Future<dynamic> request(String path, [Map? body]) async {
    final uri = Uri.parse(url + path);
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token'
    };
    final r = await (body == null
            ? http.get(uri, headers: headers)
            : http.post(uri, headers: headers, body: jsonEncode(body)))
        .timeout(const Duration(seconds: 12));
    // لا نعرض تفاصيل الاستثناء أو رد الخادم للمستخدم
    if (r.statusCode == 422 && path == '/login')
      throw UserMessage(t('راجع رقم الهاتف وكلمة المرور.',
          'Check your phone number and password.'));
    if (r.statusCode == 422 && path == '/register') {
      final errors = jsonDecode(r.body)['errors'] as Map?;
      if (errors?.containsKey('password') == true)
        throw UserMessage(t('استخدم ستة أحرف على الأقل لكلمة المرور.',
            'Use at least six characters.'));
      if (errors?.containsKey('phone') == true)
        throw UserMessage(t('رقم الهاتف مسجّل مسبقاً. جرّب تسجيل الدخول.',
            'Phone already registered. Try signing in.'));
    }
    if (r.statusCode >= 400)
      throw UserMessage(
          t('تعذر إكمال الطلب. حاول لاحقاً.', 'Please try again later.'));
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    return data;
  }

  // حفظ التوكن تحت عنوان الخادم الذي أصدره
  static Future<Map> sign(String path, Map body) async {
    final data = await request(path, body);
    await storage.write(key: url, value: data['token']);
    token = data['token'];
    return data['user'];
  }

  // التحقق من الحساب قبل استعادة الجلسة
  static Future<Map?> resume() async {
    try {
      url = await storage.read(key: 'server') ?? apiUrl;
      token = await storage.read(key: url) ?? '';
      if (token.isNotEmpty) return (await request('/profile'))['user'];
    } catch (_) {
      token = '';
    }
    return null;
  }

  // مسح الجلسة المحلية حتى عند انقطاع الاتصال
  static Future<void> logout() async {
    try {
      if (token.isNotEmpty) await request('/logout', {});
    } finally {
      token = '';
      await storage.delete(key: url);
    }
  }
}
