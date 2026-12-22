import type { ReactNode } from "react";
import { PERSONA_NAMES, type Persona } from "../../src/workspace/personas.js";
import { PersonaAvatar } from "../persona-avatar/PersonaAvatar.js";
import "../tokens.css";
import "./MessageBubble.css";

export type MessageBubbleProps = {
  from: Persona | "didi";
  text?: string;
  /** The first of several in a row shows the persona's name, the last one the character. */
  startsRun?: boolean;
  endsRun?: boolean;
  /** Three moving dots instead of a text. */
  typing?: boolean;
  /** Choices or a card, under the text at full width. */
  children?: ReactNode;
};

/** One message: Didi's on the right, a persona's on the left in that persona's colour. */
export function MessageBubble({
  from,
  text,
  startsRun = true,
  endsRun = true,
  typing = false,
  children,
}: MessageBubbleProps) {
  const spacing = startsRun ? " message--starts-run" : "";
  if (from === "didi") {
    return (
      <div className={`message message--didi${spacing}`}>
        <p className="message-text">
          <span className="visually-hidden">You: </span>
          {text}
        </p>
      </div>
    );
  }
  return (
    <div className={`message${spacing}`} data-persona={from}>
      <div className="message-face">
        {endsRun && <PersonaAvatar persona={from} busy={typing} />}
      </div>
      <div className="message-body">
        <span className={startsRun ? "message-name" : "visually-hidden"}>
          {PERSONA_NAMES[from]}
        </span>
        {typing && (
          <p className="message-text message-dots" role="status">
            <span className="visually-hidden">{PERSONA_NAMES[from]} is typing</span>
            <i />
            <i />
            <i />
          </p>
        )}
        {text !== undefined && <p className="message-text">{text}</p>}
        {children}
      </div>
    </div>
  );
}

export type JoinedLineProps = { persona: Persona; reason: string };

/** "Designer joined to look at the screen". */
export function JoinedLine({ persona, reason }: JoinedLineProps) {
  return (
    <p className="message-joined" data-persona={persona}>
      <b>{PERSONA_NAMES[persona]}</b> {reason}
    </p>
  );
}
