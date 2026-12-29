# عقد Laravel عند 4ae67d0
كل المسارات نسبية إلى /api. نوع الطلب والرد application/json. استخدم Authorization: Bearer مع التوكن في الطلبات المحمية.

| الفعل والمسار | الحقول والرد | الاستخدام |
|---|---|---|
|POST /register|name, phone, password ≥ 6 → user, token|الموبايل|
|POST /login|phone, password → user, token|كلاهما|
|GET /profile|user يحتوي role وwallet_balance|استرجاع الجلسة|
|POST /logout|حذف التوكن الحالي|كلاهما|
|POST /forgot-password|phone|معطل بالواجهات|
|POST /reset-password|phone, otp, password, password_confirmation|معطل بالواجهات|
|GET /categories|مصفوفة التصنيفات|كلاهما|
|GET /categories/{id}|تصنيف مع books|تُستخدم القائمة المحملة بدلاً من طلب إضافي|
|POST /categories|name|الإدارة|
|PUT /categories/{id}|name|الإدارة|
|DELETE /categories/{id}|يحذف الكتب التابعة أيضاً|الإدارة|
|GET /books|search وcategory_id اختياريان، مصفوفة مع category|البحث محلي بعد جلب القائمة كاملة|
|GET /books/{id}|كتاب مع category|التفاصيل من القائمة|
|POST /books|category_id,title,author,quantity,price,description|الإدارة|
|PUT /books/{id}|بيانات الكتاب|الإدارة|
|DELETE /books/{id}|مع تأكيد في الواجهة|الإدارة|

قراءة الكتب والتصنيفات عامة. تعديلهما والملف الشخصي والخروج تتطلب Sanctum. الطلبات والمحفظة جداول فقط دون مسارات، ولا يوجد تعديل للملف أو رفع غلاف. يجب أن يتولى الباك خصم الكمية مرة واحدة عند الانتقال إلى shipped.
