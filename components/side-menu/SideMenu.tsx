import { useEffect, useRef } from "react";
import { CountBadge } from "../count-badge/CountBadge.js";
import "../tokens.css";
import "./SideMenu.css";

export type MenuItem = {
  label: string;
  /** How many things there wait for Didi. */
  count?: number;
  current?: boolean;
  onOpen?: () => void;
};

export type SideMenuProps = {
  sections: MenuItem[];
  projects: MenuItem[];
  onClose?: () => void;
};

function MenuButton({ label, count = 0, current = false, onOpen }: MenuItem) {
  return (
    <button type="button" aria-current={current ? "page" : undefined} onClick={onOpen}>
      {label}
      <CountBadge count={count} />
    </button>
  );
}

/** The menu over the main chat. Escape or a tap beside it closes it. */
export function SideMenu({ sections, projects, onClose }: SideMenuProps) {
  const menu = useRef<HTMLElement>(null);
  useEffect(() => menu.current?.querySelector("button")?.focus(), []);

  return (
    <div
      className="side-menu"
      onKeyDown={(event) => event.key === "Escape" && onClose?.()}
    >
      <nav ref={menu} aria-label="Menu">
        {sections.map((item) => (
          <MenuButton key={item.label} {...item} />
        ))}
        <h2>Projects</h2>
        {projects.map((item) => (
          <MenuButton key={item.label} {...item} />
        ))}
      </nav>
      <button
        type="button"
        className="side-menu-backdrop"
        aria-label="Close the menu"
        onClick={onClose}
      />
    </div>
  );
}
