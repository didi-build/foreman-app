import "./calm-tokens.css";

export type PlanFieldValue = string;

export type PlanCardProps = {
  title: string;
  plan: PlanFieldValue;
  direction: PlanFieldValue;
  needsDidi: boolean;
  variant?: "compact" | "fullscreen";
};

/**
 * The plan card, pinned at the top, filling in as Didi answers. A tap opens it
 * full screen and each part can be edited. In the card, Plan and Direction put
 * the label on its own line above the value; Needs Didi stays on one line
 * (brief section 8).
 */
export function PlanCard({
  title,
  plan,
  direction,
  needsDidi,
  variant = "compact",
}: PlanCardProps) {
  return (
    <section
      className={`plan-card plan-card--${variant}`}
      aria-label="Plan"
    >
      <header className="plan-card-head">
        <p className="plan-card-eyebrow">Plan</p>
        <h2 className="plan-card-title">{title}</h2>
      </header>
      <div className="plan-card-body">
        <div className="plan-field">
          <p className="plan-field-label">Plan</p>
          <p className="plan-field-value">{plan}</p>
        </div>
        <div className="plan-field">
          <p className="plan-field-label">Product direction</p>
          <p className="plan-field-value">{direction}</p>
        </div>
        <div className="plan-field plan-field--inline">
          <p className="plan-field-label">Needs Didi</p>
          <p className="plan-field-value">{needsDidi ? "Yes" : "No"}</p>
        </div>
      </div>
      {variant === "compact" && (
        <button type="button" className="plan-card-expand">
          Open and edit
        </button>
      )}
    </section>
  );
}
