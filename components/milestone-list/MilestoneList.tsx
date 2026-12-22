import "../tokens.css";
import "./MilestoneList.css";

export type MilestoneState = "done" | "stuck" | "needs-didi";

export type MilestoneLine = {
  id: string;
  text: string;
  state: MilestoneState;
};

export type MilestoneListProps = {
  lines: MilestoneLine[];
};

const MARKS: Record<MilestoneState, string> = {
  done: "✓",
  stuck: "!",
  "needs-didi": "?",
};

const STATE_LABELS: Partial<Record<MilestoneState, string>> = {
  stuck: "Stuck",
  "needs-didi": "Needs you",
};

/** A submitted plan's progress: one line per milestone, read out as each one arrives. */
export function MilestoneList({ lines }: MilestoneListProps) {
  return (
    <ul className="milestone-list" aria-label="Progress" aria-live="polite">
      {lines.map(({ id, text, state }) => (
        <li key={id} className={`milestone-list-line milestone-list-line--${state}`}>
          <span className="milestone-list-mark" aria-hidden="true">
            {MARKS[state]}
          </span>
          <span className="milestone-list-text">
            {STATE_LABELS[state] !== undefined && (
              <span className="milestone-list-state">{STATE_LABELS[state]} </span>
            )}
            {text}
          </span>
        </li>
      ))}
    </ul>
  );
}
