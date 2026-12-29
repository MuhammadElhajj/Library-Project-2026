// بيانات توضيحية فقط إلى حين توفير مسارات الطلبات
import React, { useState } from "react";
import Modal from "../components/Modal";
import { Eye } from "lucide-react";
export default function Orders({ t, demo }) {
  const [detail, show] = useState(false),
    [q, search] = useState(""),
    [status, filter] = useState("");
  const states = [
    t("قيد التحضير", "Preparing"),
    t("تم الإرسال", "Shipped"),
    t("مستلمة", "Delivered"),
  ];
  const name = t("سارة علي", "Sara Ali"),
    book = "أرض زيكولا × 2";
  return (
    <>
      <h1>{t("إدارة الاستعارات", "Loans")}</h1>
      <p>
        {t(
          "بانتظار مسارات الطلبات والدفع. التعديل غير متاح.",
          "Waiting for order and payment endpoints. Editing unavailable.",
        )}
      </p>
      {demo && (
        <>
          <section>
            <input
              placeholder={t("رقم الطلب أو المستعير", "Order or borrower")}
              onChange={(e) => search(e.target.value)}
            />
            <select onChange={(e) => filter(e.target.value)}>
              <option value="">{t("كل الحالات", "Any status")}</option>
              {states.map((s) => (
                <option key={s}>{s}</option>
              ))}
            </select>
          </section>
          {("104 " + name).toLowerCase().includes(q.toLowerCase()) &&
          (!status || status === states[0]) ? (
            <article>
              <b>#104 · {name}</b>
              <p>{book} · 31.00 · 2027/01/20</p>
              <p>
                {states[0]} · {t("غير مدفوع", "Unpaid")}
              </p>
              <button onClick={() => show(true)}>
                <Eye />
                {t("التفاصيل", "Details")}
              </button>
            </article>
          ) : (
            t("لا نتائج", "No results")
          )}
          {detail && (
            <Modal
              title={t("طلب تجريبي #104", "Sample order #104")}
              close={() => show(false)}
            >
              <h3>{name}</h3>
              <p>{book}</p>
              <p>{t("الإرجاع", "Return")} · 2027/01/20</p>
              <p>{t("المجموع", "Total")} · 31.00</p>
              <p>
                {states[0]} · {t("غير مدفوع", "Unpaid")}
              </p>
            </Modal>
          )}
        </>
      )}
    </>
  );
}
