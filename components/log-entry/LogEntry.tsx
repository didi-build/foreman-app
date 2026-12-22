import { useState } from "react";
import type { LogEvent } from "../../src/workspace/types.js";
import { Button } from "../button/Button.js";
import "../tokens.css";
import "./LogEntry.css";

export type LogEntryProps = {
  event: LogEvent;
  /** When it happened, as Didi reads it. */
  time: string;
  startsOpen?: boolean;
  /** Answers whether the copy worked. */
  onCopy?: (event: LogEvent) => Promise<boolean>;
};

const LEVEL_WORDS = { ok: "Fine", warning: "Warning", error: "Problem" };

/** One technical event. A tap shows its details, to copy for debugging. */
export function LogEntry({ event, time, startsOpen = false, onCopy }: LogEntryProps) {
  const [open, setOpen] = useState(startsOpen);
  const [copied, setCopied] = useState<boolean>();
  const about = event.details.item ?? event.details.repository;

  async function copy() {
    setCopied(await onCopy?.(event));
  }

  const copyLabel =
    copied === undefined
      ? "Copy for debugging"
      : copied
        ? "Copied"
        : "Copying did not work";
  return (
    <div className="log-entry">
      <button type="button" aria-expanded={open} onClick={() => setOpen(!open)}>
        <span
          className={`log-entry-level log-entry-level--${event.level}`}
          role="img"
          aria-label={LEVEL_WORDS[event.level]}
        >
          {event.level === "ok" ? "✓" : "!"}
        </span>
        <span>
          <b>{event.text}</b>
          <small>
            {time}
            {about !== undefined && `, ${about}`}
          </small>
        </span>
      </button>
      {open && (
        <div className="log-entry-details">
          <dl>
            {Object.entries(event.details).map(([name, value]) => (
              <div key={name}>
                <dt>{name}</dt>
                <dd>{value}</dd>
              </div>
            ))}
          </dl>
          <Button label={copyLabel} variant="quiet" wide onClick={() => void copy()} />
        </div>
      )}
    </div>
  );
}
