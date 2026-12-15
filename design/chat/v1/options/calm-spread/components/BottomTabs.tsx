import "./calm-tokens.css";

export type ChatTab = "chat" | "needs-you" | "board" | "map";

export type BottomTabsProps = {
  active: ChatTab;
};

/**
 * Bottom tabs within thumb reach: Chat, Needs you, Board, and Map. A section
 * that is not built yet has no tab (brief section 5). Map and Board are not
 * built yet, so the visible tabs are Chat and Needs you.
 */
export function BottomTabs({ active }: BottomTabsProps) {
  return (
    <nav className="bottom-tabs" aria-label="Sections">
      <ul className="bottom-tabs-list">
        <li>
          <button
            type="button"
            className={`bottom-tab${active === "chat" ? " bottom-tab--active" : ""}`}
            aria-current={active === "chat" ? "page" : undefined}
          >
            Chat
          </button>
        </li>
        <li>
          <button
            type="button"
            className={`bottom-tab${active === "needs-you" ? " bottom-tab--active" : ""}`}
            aria-current={active === "needs-you" ? "page" : undefined}
          >
            Needs you
          </button>
        </li>
      </ul>
    </nav>
  );
}
