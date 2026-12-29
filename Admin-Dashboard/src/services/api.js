// إرسال الطلبات بالتوكن وإرجاع أخطاء Laravel
import { base } from "../config/server";
export async function api(path, method = "GET", body) {
  const t = (ar, en) => (localStorage.lang === "en" ? en : ar);
  const token = sessionStorage.getItem("token");
  const r = await fetch(base + path, {
    signal: AbortSignal.timeout(12000),
    method,
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      ...(token ? { Authorization: "Bearer " + token } : {}),
    },
    body: JSON.stringify(body),
  }).catch(() => {
    throw Error(
      t(
        "تعذر الاتصال بالمكتبة. تحقق من اتصالك وأعد المحاولة.",
        "Cannot reach the library. Check your connection.",
      ),
    );
  });
  if (r.status === 401) {
    sessionStorage.removeItem("token");
    window.dispatchEvent(new Event("expired"));
  }
  // توضيح سبب الخطأ دون طباعة رد Laravel أو رقم الحالة
  if (r.status === 401)
    throw Error(
      t("انتهت الجلسة. سجّل الدخول مجدداً.", "Session expired. Sign in again."),
    );
  if (r.status === 403)
    throw Error(
      t("حسابك لا يملك صلاحية هذا الإجراء.", "You do not have permission."),
    );
  if (r.status === 422) {
    if (path === "/login")
      throw Error(
        t(
          "راجع رقم الهاتف وكلمة المرور.",
          "Check your phone number and password.",
        ),
      );
    throw Error(
      path.startsWith("/categories")
        ? t("أدخل اسماً غير مكرر للتصنيف.", "Choose a unique category name.")
        : t(
            "راجع التصنيف والكمية والسعر والحقول المطلوبة.",
            "Check category, quantity, price and required fields.",
          ),
    );
  }
  if (!r.ok)
    throw Error(
      t(
        "تعذر إكمال العملية. أعد المحاولة.",
        "Could not complete the request. Try again.",
      ),
    );
  return r.json().catch(() => {
    throw Error(
      t(
        "تعذّر قراءة البيانات. أعد المحاولة.",
        "Could not load data. Try again.",
      ),
    );
  });
}
