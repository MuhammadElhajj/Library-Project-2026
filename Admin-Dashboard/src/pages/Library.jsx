// عرض الكتب والتصنيفات وتحديث القوائم بعد نجاح العملية
import React, { useEffect, useState } from "react";
import {
  Plus,
  Pencil,
  Trash2,
  Eye,
  RefreshCw,
  LibraryBig,
  Layers,
  BookOpen,
} from "lucide-react";
import Editor from "../components/Editor";
import Modal from "../components/Modal";
import { api } from "../services/api";
import * as sample from "../config/demo";
export default function Library({ t, demo }) {
  const [books, setBooks] = useState([]),
    [cats, setCats] = useState([]),
    [category, switchTab] = useState(false),
    [q, search] = useState(""),
    [id, filter] = useState(""),
    [modal, open] = useState(null),
    [error, warn] = useState(""),
    [busy, wait] = useState(false);
  async function load() {
    wait(true);
    warn("");
    try {
      const [b, c] = demo
        ? [sample.books, sample.categories]
        : await Promise.all([api("/books"), api("/categories")]);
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
  async function submit(e) {
    e.preventDefault();
    if (demo || busy) return;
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
                    <td>{Number(b.price).toFixed(2)}</td>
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
              <button disabled={busy || demo}>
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
                    item.price,
                    item.description,
                  ].join(" · ")}
            </p>
          ) : (
            <Editor {...{ item, category, cats, submit, t, busy, demo }} />
          )}
          <strong>{error}</strong>
        </Modal>
      )}
    </>
  );
}
