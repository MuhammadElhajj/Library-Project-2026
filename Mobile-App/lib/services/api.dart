// توكن Sanctum محفوظ محلياً ويُستخدم فقط مع الخادم المحدد
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/settings.dart';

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
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode >= 400)
      throw Exception(data['errors']?.values.first.first ??
          data['message'] ??
          r.statusCode);
    return data;
  }

  static Future<Map> sign(String path, Map body) async {
    final data = await request(path, body);
    await storage.write(key: url, value: data['token']);
    token = data['token'];
    return data['user'];
  }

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

  static Future<void> logout() async {
    try {
      if (token.isNotEmpty) await request('/logout', {});
    } finally {
      token = '';
      await storage.delete(key: url);
    }
  }
}
