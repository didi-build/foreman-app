import type { ReactNode } from "react";
import "./PlanCard.css";

export type PlanCardVariant = "compact" | "full";

export type PlanCardState = "draft" | "submitted";

export type PlanCardProps = {
  variant: PlanCardVariant;
  title: string;
  plan: string;
  direction: string;
  needsDidi: boolean;
  keptParts?: string[];
  state?: PlanCardState;
  loading?: boolean;
  onOpen?: () => void;
  onSubmit?: () => void;
  onEdit?: () => void;
};

function renderParts(text: string, keptParts: string[]): ReactNode {
  if (keptParts.length === 0) {
    return text;
  }
  const fragments: ReactNode[] = [];
  let remaining = text;
  let index = 0;
  while (remaining.length > 0) {
    const next = keptParts.find((part) => remaining.startsWith(part));
    if (!next) {
      fragments.push(remaining);
      break;
    }
    fragments.push(
      <span key={`kept-${index}`} className="plan-card__kept" aria-label="kept by Didi">
        Didi kept
      </span>,
    );
    fragments.push(next);
    remaining = remaining.slice(next.length);
    index += 1;
  }
  return fragments;
}

export function PlanCard({
  variant,
  title,
  plan,
  direction,
  needsDidi,
  keptParts = [],
  state = "draft",
  loading = false,
  onOpen,
  onSubmit,
  onEdit,
}: PlanCardProps) {
  const stateLabel = state === "submitted" ? "Submitted" : "Draft plan";
  const classes = ["plan-card"];
  if (variant === "full") classes.push("plan-card--full");
  if (loading) classes.push("plan-card--loading");

  return (
    <section
      className={classes.join(" ")}
      aria-label="Plan"
      data-component="plan-card"
      data-variant={variant}
    >
      <div className="plan-card__head">
        <h2 className="plan-card__title">{title}</h2>
        <span className="plan-card__state">{stateLabel}</span>
      </div>
      <dl className="plan-card__rows">
        <div className="plan-card__row">
          <dt className="plan-card__term">Plan</dt>
          <dd className="plan-card__definition">{renderParts(plan, keptParts)}</dd>
        </div>
        <div className="plan-card__row">
          <dt className="plan-card__term">Direction</dt>
          <dd className="plan-card__definition">{renderParts(direction, keptParts)}</dd>
        </div>
        <div className="plan-card__row plan-card__row--inline">
          <dt className="plan-card__term">Needs Didi</dt>
          <dd className="plan-card__definition">{needsDidi ? "Yes" : "No"}</dd>
        </div>
      </dl>
      {variant === "compact" ? (
        <a
          className="plan-card__open"
          href="#"
          onClick={(event) => {
            event.preventDefault();
            onOpen?.();
          }}
        >
          Open plan
        </a>
      ) : (
        <div className="plan-card__actions">
          <a
            className="plan-card__edit"
            href="#"
            onClick={(event) => {
              event.preventDefault();
              onEdit?.();
            }}
          >
            Edit
          </a>
          <button
            type="button"
            className="plan-card__submit"
            onClick={() => onSubmit?.()}
            disabled={loading}
            aria-label="Submit plan"
          >
            Submit plan
          </button>
        </div>
      )}
    </section>
  );
}
