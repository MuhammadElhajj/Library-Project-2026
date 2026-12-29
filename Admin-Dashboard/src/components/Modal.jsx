// نافذة مشتركة تحصر التركيز وتدعم الإغلاق بمفتاح الهروب
import React, { useEffect, useRef } from "react";
import { X } from "lucide-react";
export default function Modal({ title, close, children }) {
  const ref = useRef();
  useEffect(() => {
    ref.current.showModal();
  }, []);
  return (
    <dialog ref={ref} onCancel={close} aria-label={title}>
      <header>
        <button aria-label="Close" onClick={close}>
          <X />
        </button>
        <h2>{title}</h2>
        <i />
      </header>
      {children}
    </dialog>
  );
}
