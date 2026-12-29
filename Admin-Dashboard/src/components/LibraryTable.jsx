// عرض النتائج بعد التصفية وتمرير الإجراء المختار إلى صفحة الإدارة
import React from "react";
import { Pencil, Trash2, Eye } from "lucide-react";
export default function LibraryTable({
  rows,
  title,
  category,
  qty,
  name,
  t,
  open,
}) {
  return (
    <table>
      <thead>
        <tr>
          {[
            title,
            ...(category
              ? [t("عدد الكتب", "Books")]
              : [
                  t("المؤلف", "Author"),
                  t("التصنيف", "Category"),
                  t("الكمية", "Quantity"),
                  t("السعر", "Price"),
                ]),
            t("الإجراءات", "Actions"),
          ].map((h) => (
            <th key={h}>{h}</th>
          ))}
        </tr>
      </thead>
      <tbody>
        {rows.map((b) => (
          <tr key={b.id}>
            <td>{b.title || b.name}</td>
            {category ? (
              <td>{qty(b)}</td>
            ) : (
              <>
                <td>{b.author}</td>
                <td>{name(b)}</td>
                <td>{b.quantity}</td>
                <td>
                  <bdi dir="ltr">{Number(b.price).toFixed(2)} L.S</bdi>
                </td>
              </>
            )}
            <td>
              <div className="tools">
                {[
                  [Eye, "view", t("تفاصيل", "Details")],
                  [Pencil, "edit", t("تعديل", "Edit")],
                  [Trash2, "delete", t("حذف", "Delete")],
                ].map(([Icon, mode, label]) => (
                  <button
                    title={label}
                    key={mode}
                    onClick={() => open({ mode, item: b })}
                  >
                    <Icon />
                  </button>
                ))}
              </div>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
