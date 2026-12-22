import "../tokens.css";
import "./BottomTabs.css";

export type BottomTab = {
  label: string;
  href: string;
  current: boolean;
};

export type BottomTabsProps = {
  /** Only the sections that are built (brief section 5). */
  tabs: BottomTab[];
};

export function BottomTabs({ tabs }: BottomTabsProps) {
  return (
    <nav className="bottom-tabs" aria-label="Sections">
      {tabs.map(({ label, href, current }) => (
        <a
          key={href}
          className="bottom-tabs-tab"
          href={href}
          aria-current={current ? "page" : undefined}
          onClick={current ? (event) => event.preventDefault() : undefined}
        >
          {label}
        </a>
      ))}
    </nav>
  );
}
