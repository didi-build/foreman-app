import "../tokens.css";
import "./PlanCard.css";

export type PlanCardProps = {
  title: string;
  plan: string;
  direction: string;
  /** `null` until it is decided. */
  needsDidi: boolean | null;
  onOpen?: () => void;
};

const NOT_DECIDED = "Not decided yet";

function needsDidiText(needsDidi: boolean | null): string {
  if (needsDidi === null) return "";
  return needsDidi ? "Yes" : "No";
}

type PartProps = { label: string; value: string; name: string; inline?: boolean };

function Part({ label, value, name, inline = false }: PartProps) {
  const empty = value === "";
  return (
    <span className={`plan-card-part${inline ? " plan-card-part--inline" : ""}`}>
      <span className="plan-card-label">{label} </span>
      <span
        className={`plan-card-value plan-card-value--${name}${empty ? " plan-card-value--empty" : ""}`}
      >
        {empty ? NOT_DECIDED : value}
      </span>
    </span>
  );
}

/** The plan so far, pinned above the chat. A tap opens it full screen (brief section 8). */
export function PlanCard({ title, plan, direction, needsDidi, onOpen }: PlanCardProps) {
  return (
    <button type="button" className="plan-card" onClick={onOpen}>
      <span className="plan-card-head">
        <span className="plan-card-title">
          {title === "" ? "Untitled plan" : title}
        </span>
        <span className="plan-card-open">Open</span>
      </span>
      <Part label="Plan" value={plan} name="plan" />
      <Part label="Direction" value={direction} name="direction" />
      <Part
        label="Needs Didi"
        value={needsDidiText(needsDidi)}
        name="needs-didi"
        inline
      />
    </button>
  );
}
