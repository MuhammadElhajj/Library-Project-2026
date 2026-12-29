// عنوان المحاكي أو خادم الويب، يمكن استبداله عند البناء
import 'package:flutter/foundation.dart';

const apiUrl = String.fromEnvironment('API_URL',
    defaultValue:
        kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api');
// تثبيت اتجاه السعر داخل السطر العربي
String priceLabel(num n) => '\u2066${n.toStringAsFixed(2)} L.S\u2069';
bool english = false;
String t(String ar, String en) => english ? en : ar;
