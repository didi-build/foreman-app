import "../tokens.css";
import "./CountBadge.css";

export type CountBadgeProps = {
  count: number;
};

/** How many things wait for Didi. Nothing at all when none do. */
export function CountBadge({ count }: CountBadgeProps) {
  if (count === 0) return null;
  return (
    <span className="count-badge">
      {count}
      <span className="visually-hidden"> waiting for you</span>
    </span>
  );
}
