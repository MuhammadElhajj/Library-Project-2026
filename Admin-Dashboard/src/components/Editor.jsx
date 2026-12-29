// حقول الكتاب والتصنيف حسب قواعد التحقق في Laravel
import React from "react";
export default function Editor({
  item,
  category,
  cats,
  submit,
  t,
  busy,
  demo,
}) {
  const field = (key, label, type = "text") => (
    <label>
      {label}
      <input
        name={key}
        type={type}
        required
        maxLength={255}
        min={0}
        step={key === "price" ? ".01" : "1"}
        defaultValue={item[key]}
      />
    </label>
  );
  return (
    <form onSubmit={submit}>
      {category ? (
        field("name", t("اسم التصنيف", "Category name"))
      ) : (
        <>
          {field("title", t("اسم الكتاب", "Title"))}
          <label>
            {t("التصنيف", "Category")}
            <select
              name="category_id"
              defaultValue={item.category_id || ""}
              required
            >
              <option value="">{t("اختر التصنيف", "Select")}</option>
              {cats.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </select>
          </label>
          {field("author", t("المؤلف", "Author"))}
          <section>
            {field("quantity", t("الكمية", "Quantity"), "number")}
            {field("price", t("السعر", "Price"), "number")}
          </section>
          <label>
            {t("الوصف", "Description")}
            <textarea name="description" defaultValue={item.description} />
          </label>
        </>
      )}
      <button className="primary" disabled={busy || demo}>
        {demo ? t("معاينة دون حفظ", "Preview only") : t("حفظ", "Save")}
      </button>
    </form>
  );
}
