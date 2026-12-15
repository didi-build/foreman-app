import "./calm-tokens.css";

export type MilestoneLine = {
  label: string;
  state: "done" | "next" | "stuck" | "needs-didi";
};

export type MilestoneListProps = {
  lines: MilestoneLine[];
  runningCost: number;
};

/**
 * One line per milestone, and a line when something is stuck or needs Didi
 * (brief section 8).
 */
export function MilestoneList({ lines, runningCost }: MilestoneListProps) {
  return (
    <section className="milestone-list" aria-label="Milestones">
      <ul className="milestone-list-items">
        {lines.map((line) => (
          <li key={line.label} className={`milestone-line milestone-line--${line.state}`}>
            <span className="milestone-line-bullet" aria-hidden="true">
              {line.state === "done" ? "•" : line.state === "next" ? "›" : "!"}
            </span>
            <span className="milestone-line-label">{line.label}</span>
            {line.state === "stuck" && (
              <span className="milestone-line-tag">Stuck</span>
            )}
            {line.state === "needs-didi" && (
              <span className="milestone-line-tag">Needs Didi</span>
            )}
          </li>
        ))}
      </ul>
      <p className="milestone-list-cost">${runningCost.toFixed(2)}</p>
    </section>
  );
}
