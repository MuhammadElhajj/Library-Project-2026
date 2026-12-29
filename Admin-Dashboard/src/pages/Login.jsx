// فحص دور الحساب قبل فتح شاشة الإدارة
import React, { useState } from "react";
import { LibraryBig, Phone, Lock } from "lucide-react";
import { api } from "../services/api";
export default function Login({ t, start }) {
  const [error, set] = useState(""),
    [busy, wait] = useState(false);
  // لا نخزن التوكن إلا بعد التحقق من الحساب
  async function login(e) {
    e.preventDefault();
    wait(true);
    set("");
    try {
      const data = await api(
        "/login",
        "POST",
        Object.fromEntries(new FormData(e.target)),
      );
      if (!data.token || data.user.role !== "admin")
        throw Error(t("هذا الحساب ليس مسؤولاً", "Admin access required"));
      sessionStorage.setItem("token", data.token);
      start(data.user);
    } catch (err) {
      set(err.message);
    } finally {
      wait(false);
    }
  }
  return (
    <form className="login" onSubmit={login}>
      <LibraryBig size={54} />
      <h1>{t("دخول الإدارة", "Admin sign in")}</h1>
      <label>
        <Phone />
        {t("رقم الهاتف", "Phone")}
        <input name="phone" type="tel" required />
      </label>
      <label>
        <Lock />
        {t("كلمة المرور", "Password")}
        <input name="password" type="password" required />
      </label>
      <strong>{error}</strong>
      <button className="primary" disabled={busy}>
        {t("تسجيل الدخول", "Sign in")}
      </button>
    </form>
  );
}
