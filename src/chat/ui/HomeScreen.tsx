import { BottomTabs } from "../../../components/bottom-tabs/BottomTabs.js";
import { HeroBanner } from "../../../components/hero-banner/HeroBanner.js";
import "../../../components/tokens.css";
import type { ChatSummary, Project } from "../types.js";
import "./chat.css";

export type HomeScreenProps = {
  projects: Project[];
  chats: ChatSummary[];
  /** Said plainly at the top while the app runs on sample data. */
  notice?: string;
  onStart: (projectSlug: string) => void;
  onOpenChat: (chatId: string) => void;
};

const STAGE_TEXT: Record<ChatSummary["stage"], string> = {
  shaping: "Being shaped",
  ready: "Ready to submit",
  submitted: "Submitted",
};

/** The Chat section's first screen: start a plan on a project, or open an earlier chat. */
export function HomeScreen({
  projects,
  chats,
  notice,
  onStart,
  onOpenChat,
}: HomeScreenProps) {
  return (
    <div className="chat-page">
      <main className="chat-page-body">
        <HeroBanner title="What are we building?" />
        {notice !== undefined && (
          <p className="chat-page-note chat-page-small">{notice}</p>
        )}
        <h2 className="chat-page-heading">Start a plan for</h2>
        <ul className="tiles">
          {projects.map(({ slug, purpose }) => (
            <li key={slug}>
              <button type="button" className="tile" onClick={() => onStart(slug)}>
                <span className="tile-name">{slug}</span>{" "}
                <span className="tile-detail">{purpose}</span>
              </button>
            </li>
          ))}
        </ul>
        {chats.length > 0 && (
          <>
            <h2 className="chat-page-heading">Your chats</h2>
            <ul className="tiles tiles--rows">
              {chats.map((chat) => (
                <li key={chat.id}>
                  <button
                    type="button"
                    className="tile"
                    onClick={() => onOpenChat(chat.id)}
                  >
                    <span className="tile-name">{chat.title}</span>{" "}
                    <span className="tile-detail">
                      {chat.projectSlug},{" "}
                      {chat.needsDidi ? (
                        <span className="tile-needs-you">needs you</span>
                      ) : (
                        STAGE_TEXT[chat.stage].toLowerCase()
                      )}
                    </span>
                  </button>
                </li>
              ))}
            </ul>
          </>
        )}
      </main>
      <div className="chat-page-bottom">
        <BottomTabs tabs={[{ label: "Chat", href: "/", current: true }]} />
      </div>
    </div>
  );
}
