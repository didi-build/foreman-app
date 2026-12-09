import "./RunningCost.css";

export type RunningCostProps = {
  cost?: number;
  loading?: boolean;
  error?: boolean;
  offline?: boolean;
};

const LOADING_TEXT = "Loading cost…";
const ERROR_TEXT = "Cost couldn't load";
const OFFLINE_TEXT = "Offline — cost not shown";

export function RunningCost({
  cost,
  loading = false,
  error = false,
  offline = false,
}: RunningCostProps) {
  // Default loaded state - show the actual cost
  if (cost !== undefined && !loading && !error && !offline) {
    return <div className="running-cost">${cost.toFixed(2)}</div>;
  }

  // Loading state
  if (loading) {
    return (
      <div className="running-cost running-cost--placeholder" aria-label={LOADING_TEXT}>
        {LOADING_TEXT}
      </div>
    );
  }

  // Error state
  if (error) {
    return (
      <div className="running-cost running-cost--placeholder" aria-label={ERROR_TEXT}>
        {ERROR_TEXT}
      </div>
    );
  }

  // Offline state
  if (offline) {
    return (
      <div className="running-cost running-cost--placeholder" aria-label={OFFLINE_TEXT}>
        {OFFLINE_TEXT}
      </div>
    );
  }

  // Fallback for undefined cost with no states
  return <div className="running-cost running-cost--placeholder">$0.00</div>;
}
