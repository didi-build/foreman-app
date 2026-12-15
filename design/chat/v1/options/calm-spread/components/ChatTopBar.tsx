import "./calm-tokens.css";

export type ChatTopBarProps = {
  projectName: string;
  offline?: boolean;
};

/**
 * The chat top bar: project name on the left, network state on the right.
 */
export function ChatTopBar({ projectName, offline = false }: ChatTopBarProps) {
  return (
    <header className="chat-top-bar" aria-label={`Chat for ${projectName}`}>
      <p className="chat-top-bar-project">{projectName}</p>
      <p className="chat-top-bar-state">
        {offline ? "Offline" : "Online"}
      </p>
    </header>
  );
}
