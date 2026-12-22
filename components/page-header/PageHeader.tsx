import type { ReactNode } from "react";
import { CountBadge } from "../count-badge/CountBadge.js";
import { Icon, type IconName } from "../icon/Icon.js";
import "../tokens.css";
import "./PageHeader.css";

export type HeaderAction = {
  icon: IconName;
  label: string;
  /** How many things wait behind it. */
  count?: number;
  onClick?: () => void;
};

export type PageHeaderProps = {
  title: string;
  subtitle?: string;
  start: HeaderAction;
  end?: HeaderAction;
  /** A character beside the title. */
  face?: ReactNode;
  /** Something that only shows at the end, such as the characters in a thread. */
  aside?: ReactNode;
};

function HeaderButton({ icon, label, count = 0, onClick }: HeaderAction) {
  return (
    <button
      type="button"
      className="page-header-button"
      aria-label={label}
      onClick={onClick}
    >
      <Icon name={icon} />
      <CountBadge count={count} />
    </button>
  );
}

export function PageHeader({
  title,
  subtitle,
  start,
  end,
  face,
  aside,
}: PageHeaderProps) {
  return (
    <header className="page-header">
      <HeaderButton {...start} />
      {face}
      <div className="page-header-title">
        <h1>{title}</h1>
        {subtitle !== undefined && <p>{subtitle}</p>}
      </div>
      {aside}
      {end && <HeaderButton {...end} />}
    </header>
  );
}
