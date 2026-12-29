// تبديل اللغة واستعادة جلسة المسؤول بعد التحقق من الباك
import React, { useEffect, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  LibraryBig,
  LogOut,
  Languages,
  BookOpen,
  ClipboardList,
} from "lucide-react";
import Login from "./pages/Login";
import Library from "./pages/Library";
import Orders from "./pages/Orders";
import { api } from "./services/api";
import "./styles/app.css";
function App() {
  const [user, start] = useState(null),
    [en, lang] = useState(localStorage.lang === "en"),
    [orders, select] = useState(false),
    [loading, wait] = useState(!!sessionStorage.token);
  const t = (ar, eng) => (en ? eng : ar);
  useEffect(() => {
    document.documentElement.dir = en ? "ltr" : "rtl";
    document.documentElement.lang = localStorage.lang = en ? "en" : "ar";
  }, [en]);
  useEffect(() => {
    window.addEventListener("expired", () => start(null));
    if (sessionStorage.token)
      api("/profile")
        .then(({ user }) => {
          if (user.role === "admin") start(user);
          else sessionStorage.removeItem("token");
        })
        .catch(() => sessionStorage.removeItem("token"))
        .finally(() => wait(false));
  }, []);
  // إنهاء الجلسة المحلية حتى عند تعذر الوصول إلى الخادم
  async function exit() {
    try {
      await api("/logout", "POST");
    } catch {
      alert(t("تعذر تأكيد الخروج على الخادم", "Server logout unconfirmed"));
    }
    sessionStorage.removeItem("token");
    start(null);
    select(false);
  }
  return (
    <>
      <nav>
        <b>
          <LibraryBig />
          Borrow Me
        </b>
        {user && (
          <>
            <button
              className={!orders ? "active" : ""}
              onClick={() => select(false)}
            >
              <BookOpen />
              {t("المكتبة", "Library")}
            </button>
            <button
              className={orders ? "active" : ""}
              onClick={() => select(true)}
            >
              <ClipboardList />
              {t("الاستعارات", "Loans")}
            </button>
          </>
        )}
        <span />
        <button onClick={() => lang(!en)}>
          <Languages />
          {t("EN", "عربي")}
        </button>
        {user && (
          <button aria-label="Logout" onClick={exit}>
            <LogOut />
          </button>
        )}
      </nav>
      {loading ? (
        "…"
      ) : !user ? (
        <Login {...{ t, start }} />
      ) : (
        <main>{orders ? <Orders t={t} /> : <Library t={t} />}</main>
      )}
    </>
  );
}
createRoot(document.getElementById("root")).render(<App />);
