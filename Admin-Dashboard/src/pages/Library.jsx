// عرض الكتب والتصنيفات وتحديث القوائم بعد نجاح العملية
import React, { useEffect, useState } from "react";
import { Plus, RefreshCw, LibraryBig, Layers, BookOpen } from "lucide-react";
import Editor from "../components/Editor";
import Modal from "../components/Modal";
import { api } from "../services/api";
import LibraryTable from "../components/LibraryTable";
export default function Library({ t }) {
  const [books, setBooks] = useState([]),
    [cats, setCats] = useState([]),
    [category, switchTab] = useState(false),
    [q, search] = useState(""),
    [id, filter] = useState(""),
    [modal, open] = useState(null),
    [error, warn] = useState(""),
    [busy, wait] = useState(false);
  // نجلب القائمتين معاً لربط كل كتاب باسم التصنيف
  async function load() {
    wait(true);
    warn("");
    try {
      const [b, c] = await Promise.all([api("/books"), api("/categories")]);
      setBooks(b);
      setCats(c);
    } catch (e) {
      warn(e.message);
    } finally {
      wait(false);
    }
  }
  useEffect(() => {
    load();
  }, []);
  const name = (b) => cats.find((c) => c.id === b.category_id)?.name;
  // تطبيق البحث والتصنيف على القائمة المحملة
  const rows = (category ? cats : books).filter(
    (b) =>
      (category || !id || String(b.category_id) === id) &&
      [b.name, b.title, b.author, name(b)]
        .join(" ")
        .toLowerCase()
        .includes(q.trim().toLowerCase()),
  );
  const item = modal?.item || {},
    remove = modal?.mode === "delete",
    view = modal?.mode === "view";
  const close = () => {
    if (!busy) {
      open(null);
      warn("");
    }
  };
  // نحدث الجدول من الخادم بعد قبول التعديل
  async function submit(e) {
    e.preventDefault();
    if (busy) return;
    wait(true);
    warn("");
    try {
      await api(
        (category ? "/categories" : "/books") + (item.id ? "/" + item.id : ""),
        remove ? "DELETE" : item.id ? "PUT" : "POST",
        remove ? undefined : Object.fromEntries(new FormData(e.target)),
      );
      open(null);
      await load();
    } catch (err) {
      warn(err.message);
    } finally {
      wait(false);
    }
  }
  const title = category ? t("التصنيفات", "Categories") : t("الكتب", "Books");
  const add = category
    ? t("إضافة تصنيف", "Add category")
    : t("إضافة كتاب", "Add book");
  const qty = (b) => books.filter((x) => x.category_id === b.id).length;
  return (
    <>
      <h1>{t("إدارة المكتبة", "Library management")}</h1>
      <div className="stats">
        {[
          [LibraryBig, t("الكتب", "Books"), books.length],
          [Layers, t("التصنيفات", "Categories"), cats.length],
          [
            BookOpen,
            t("النسخ المتوفرة", "Available copies"),
            books.reduce((sum, b) => sum + b.quantity, 0),
          ],
        ].map(([Icon, label, n]) => (
          <article key={label}>
            <Icon />
            <b>{n}</b>
            {label}
          </article>
        ))}
      </div>
      <section>
        {[false, true].map((c) => (
          <button
            key={String(c)}
            className={category === c ? "active" : ""}
            onClick={() => {
              switchTab(c);
              search("");
              filter("");
            }}
          >
            {c ? t("التصنيفات", "Categories") : t("الكتب", "Books")}
          </button>
        ))}
        <span />
        <button disabled={busy} onClick={load} aria-label="Refresh">
          <RefreshCw />
        </button>
        <button className="primary" onClick={() => open({ mode: "edit" })}>
          <Plus />
          {add}
        </button>
      </section>
      <section>
        <input
          placeholder={
            category
              ? t("ابحث عن تصنيف", "Find a category")
              : t(
                  "ابحث باسم الكتاب أو المؤلف أو التصنيف",
                  "Title, author or category",
                )
          }
          value={q}
          onChange={(e) => search(e.target.value)}
        />
        {!category && (
          <select value={id} onChange={(e) => filter(e.target.value)}>
            <option value="">{t("كل التصنيفات", "All categories")}</option>
            {cats.map((c) => (
              <option key={c.id} value={c.id}>
                {c.name}
              </option>
            ))}
          </select>
        )}
      </section>
      {!modal && <strong>{error}</strong>}
      <div className="scroll">
        <LibraryTable {...{ rows, title, category, qty, name, t, open }} />
        {!rows.length && <p>{busy ? "…" : t("لا توجد نتائج", "No results")}</p>}
      </div>
      {modal && (
        <Modal
          close={close}
          title={
            remove
              ? t("تأكيد الحذف", "Confirm delete")
              : view
                ? item.title || item.name
                : item.id
                  ? t("تعديل", "Edit")
                  : add
          }
        >
          {remove ? (
            <form onSubmit={submit}>
              <p>{item.title || item.name}</p>
              {category && (
                <strong>
                  {t(
                    "سيُحذف التصنيف وكل كتبه وعددها ",
                    "Also deletes all books in this category: ",
                  )}
                  {qty(item)}
                </strong>
              )}
              <button disabled={busy}>
                {t("حذف نهائي", "Delete permanently")}
              </button>
            </form>
          ) : view ? (
            <p>
              {category
                ? books
                    .filter((b) => b.category_id === item.id)
                    .map((b) => b.title)
                    .join(" · ") || "—"
                : [
                    item.author,
                    name(item),
                    item.quantity,
                    Number(item.price).toFixed(2) + " L.S",
                    item.description,
                  ].join(" · ")}
            </p>
          ) : (
            <Editor {...{ item, category, cats, submit, t, busy }} />
          )}
          <strong>{error}</strong>
        </Modal>
      )}
    </>
  );
}
