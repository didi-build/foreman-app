import { BottomTabs } from "../../../components/bottom-tabs/BottomTabs.js";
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
        <h1 className="chat-page-title">Chat</h1>
        {notice !== undefined && (
          <p className="chat-page-muted chat-page-small">{notice}</p>
        )}
        <h2 className="chat-page-heading">Start a plan for</h2>
        <ul className="chat-list">
          {projects.map(({ slug, purpose }) => (
            <li key={slug}>
              <button
                type="button"
                className="chat-list-row"
                onClick={() => onStart(slug)}
              >
                <span className="chat-list-name">{slug}</span>{" "}
                <span className="chat-list-detail">{purpose}</span>
              </button>
            </li>
          ))}
        </ul>
        {chats.length > 0 && (
          <>
            <h2 className="chat-page-heading">Your chats</h2>
            <ul className="chat-list">
              {chats.map((chat) => (
                <li key={chat.id}>
                  <button
                    type="button"
                    className="chat-list-row"
                    onClick={() => onOpenChat(chat.id)}
                  >
                    <span className="chat-list-name">{chat.title}</span>{" "}
                    <span className="chat-list-detail">
                      {chat.projectSlug},{" "}
                      {chat.needsDidi ? (
                        <strong>needs you</strong>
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
