// إرسال الطلبات بالتوكن وإرجاع أخطاء Laravel
import { base } from "../config/server";
export async function api(path, method = "GET", body) {
  const token = sessionStorage.getItem("token");
  const r = await fetch(base + path, {
    method,
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      ...(token ? { Authorization: "Bearer " + token } : {}),
    },
    body: JSON.stringify(body),
  });
  if (r.status === 401) {
    sessionStorage.removeItem("token");
    window.dispatchEvent(new Event("expired"));
  }
  const data = await r.json().catch(() => ({}));
  if (!r.ok)
    throw Error(
      Object.values(data.errors || {})
        .flat()
        .join(" ") ||
        data.message ||
        String(r.status),
    );
  return data;
}
