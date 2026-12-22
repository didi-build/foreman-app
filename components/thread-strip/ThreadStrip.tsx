import type { Persona } from "../../src/workspace/personas.js";
import { PersonaStack } from "../persona-avatar/PersonaAvatar.js";
import "../tokens.css";
import "./ThreadStrip.css";

export type ThreadPill = {
  id: string;
  title: string;
  team: Persona[];
  needsDidi: boolean;
};

export type ThreadStripProps = {
  threads: ThreadPill[];
  onOpen?: (threadId: string) => void;
};

/** The open threads, floating over the top of the main chat. */
export function ThreadStrip({ threads, onOpen }: ThreadStripProps) {
  if (threads.length === 0) return null;
  return (
    <nav className="thread-strip" aria-label="Open threads">
      {threads.map(({ id, title, team, needsDidi }) => (
        <button
          key={id}
          type="button"
          className={needsDidi ? "thread-strip-needs-didi" : undefined}
          aria-label={`Open thread: ${title}${needsDidi ? ", needs you" : ""}`}
          onClick={() => onOpen?.(id)}
        >
          <PersonaStack personas={team.length > 0 ? team : ["foreman"]} />
          <span>{title}</span>
        </button>
      ))}
    </nav>
  );
}
