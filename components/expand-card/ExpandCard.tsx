import { useState, type ReactNode } from "react";
import { Icon } from "../icon/Icon.js";
import "../tokens.css";
import "./ExpandCard.css";

export type ExpandCardProps = {
  title: string;
  /** The one thing to know without opening it. */
  headline: string;
  detail: string;
  startsOpen?: boolean;
  children?: ReactNode;
};

/** A summary that opens in place. */
export function ExpandCard({
  title,
  headline,
  detail,
  startsOpen = false,
  children,
}: ExpandCardProps) {
  const [open, setOpen] = useState(startsOpen);
  return (
    <section className="expand-card">
      <button type="button" aria-expanded={open} onClick={() => setOpen(!open)}>
        <span className="expand-card-title">
          {title}
          <Icon name="chevron" flipped={open} />
        </span>
        <span className="expand-card-summary">
          <b>{headline}</b>
          <span>{detail}</span>
        </span>
      </button>
      {open && <div className="expand-card-body">{children}</div>}
    </section>
  );
}
