// لا نعرض طلبات أو مبالغ قبل توفر مصدرها في الخادم
import React from "react";
export default function Orders({ t }) {
  return (
    <>
      <h1>{t("إدارة الاستعارات", "Loans")}</h1>
      <article>
        {t(
          "عرض طلبات الاستعارة وتحديثها غير متاحين حالياً.",
          "Viewing and updating loans is currently unavailable.",
        )}
      </article>
    </>
  );
}
