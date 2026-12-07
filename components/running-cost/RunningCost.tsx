import "./RunningCost.css";

export type RunningCostVariant = "line";

export type RunningCostState = "default" | "loading" | "error" | "offline";

export type RunningCostProps = {
  variant: RunningCostVariant;
  usd: number;
  caption?: string;
  state?: RunningCostState;
};

function formatUsd(value: number): string {
  const rounded = Math.round(value * 100) / 100;
  return `$${rounded.toFixed(2)}`;
}

export function RunningCost({
  variant,
  usd,
  caption = "this chat",
  state = "default",
}: RunningCostProps) {
  return (
    <span
      className={`running-cost running-cost--${state}`}
      data-component="running-cost"
      data-variant={variant}
      aria-label={state === "default" ? `${formatUsd(usd)} ${caption}` : state}
    >
      {state === "default" ? `${formatUsd(usd)} ${caption}` : null}
      {state === "loading" ? "Loading cost…" : null}
      {state === "error" ? "Cost unavailable" : null}
      {state === "offline" ? "Offline" : null}
    </span>
  );
}
