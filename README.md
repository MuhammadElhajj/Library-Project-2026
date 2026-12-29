# Borrow Me | Library Project
[دليل التسليم والإصدارات PDF](Borrow-Me-Guide.pdf) · التطبيق واللوحة يحتاجان خادم Laravel. يستطيع الزائر تصفح الفهرس دون تسجيل الدخول. لا توجد بيانات محلية بديلة.

## تجربة الهاتف
من [Actions](https://github.com/MuhammadElhajj/Library-Project-2026/actions/workflows/build.yml) اختر تشغيلاً ناجحاً ثم Library-APK وفك الضغط. النسخة موقعة بمفتاح Debug وقد يلزم حذف النسخة السابقة إذا اختلف مفتاح التوقيع. لا تستخدم بيانات حقيقية. من الإعدادات أعلى تسجيل الدخول اكتب عنوان الخادم الموثوق منتهياً بـ /api. لا ترسل بيانات حساسة عبر HTTP.

## الحصول على الباك الأصلي
لا تغيّر ملفات Laravel. المستودع العام يحتوي على الواجهتين. إن كان مجلد Backend موجوداً في النسخة المضغوطة تخطّ تنزيله.
```sh
git clone https://github.com/MuhammadElhajj/Library-Project-2026.git
cd Library-Project-2026
git clone https://github.com/Yamen200561/library-api-v2.git Backend
git -C Backend checkout 4ae67d03652ca2ef20e2f202e42a1836b49e3426
```
## تشغيل نسخة اختبار محلية
استخدم PHP ^8.2 المتوافق مع القفل وComposer وSQLite وNode 22.12 أو أحدث. نفذ الأوامر التالية في نسخة جديدة فقط. لا تستبدل ملف بيئة موجوداً.
```sh
cd Backend
composer install
npm install
cp .env.example .env
php artisan key:generate
touch database/database.sqlite
php artisan migrate
php artisan serve
```
للهاتف على شبكة خاصة موثوقة شغّل الخادم على عنوان جهازك المحلي واستخدم مثلاً http://192.168.1.20:8000/api بعد استبدال العنوان. لا تنشر هذه النسخة على الإنترنت. اطلب حساب مسؤول من صاحب الباك. في قاعدة اختبار جديدة فقط يمكن تغيير حقل role لحساب تجريبي إلى admin يدوياً بعد تسجيله. التسجيل العادي ينشئ user.

## تشغيل لوحة الإدارة
من جذر المشروع في طرفية جديدة
```sh
cd Admin-Dashboard
npm ci
npm run dev
```
العنوان الافتراضي http://127.0.0.1:8000/api ويمكن تحديد VITE_API_URL قبل التشغيل أو البناء. للبناء استخدم npm run build. React وReact DOM 18.3.1 وVite 5.4.21.

## تشغيل تطبيق الهاتف
Flutter 3.29.3 مع Dart 3.7.2 وhttp 1.2.2. استخدم JDK 17 وAndroid SDK 35 للبناء.
```sh
cd Mobile-App
flutter pub get
flutter test
flutter run -d chrome
flutter build apk --debug
```
المحاكي يستخدم 10.0.2.2 والويب يستخدم 127.0.0.1. يمكن تمرير --dart-define=API_URL=http://192.168.1.20:8000/api عند التشغيل. استخدم localhost أو HTTPS لتخزين جلسة الويب. ملفات الإصدارات المقفلة مرفقة.

## حدود النسخة
- الاستعارات مسودة محلية والدفع غير متاح. لا توجد مسارات لتنفيذها. لا يخصم التطبيق أي كمية.
- التحقق من دور المسؤول بالواجهة لا يحمي API. يجب على صاحب الباك فرض الصلاحيات قبل استخدام بيانات حقيقية.
- استعادة كلمة المرور غير مفعّلة في الواجهة لأن الخادم يكشف رمز الاستعادة ويعتمد على خدمة خارجية. التسجيل لا يتطلب OTP.
- لا توجد إضافة مفضلة أو تقارير زمنية أو إشعارات. راجع API-MAPPING.md وTESTING.md وSTUDY-GUIDE.md قبل المناقشة.
- راجعوا قواعد الجامعة حول العمل الشخصي والتشابه قبل التسليم. لا تعتمدوا هذه النسخة كإثبات لاستيفاء شرط الربط.

## صور الواجهات
[تحميل Android](https://github.com/MuhammadElhajj/Library-Project-2026/releases/download/preview-52612602771/Library-Preview.apk) · [كل الصور](Screenshots)

![المكتبة](Screenshots/mobile-library.png)
![الإدارة](Screenshots/admin-library.png)
