// The sums behind the cost card and Insights.
import type { CostEntry } from "./types.js";

export function formatUsd(usd: number): string {
  return `$${usd.toFixed(2)}`;
}

export function totalCost(costs: CostEntry[]): number {
  return costs.reduce((sum, { usd }) => sum + usd, 0);
}

/** The total for each of `keys`, in their order, by one field of the entries. */
export function costBy<Field extends "day" | "projectId" | "persona">(
  costs: CostEntry[],
  field: Field,
  keys: CostEntry[Field][],
): { key: CostEntry[Field]; usd: number }[] {
  return keys.map((key) => ({
    key,
    usd: totalCost(costs.filter((entry) => entry[field] === key)),
  }));
}

/** The seven days that end today, oldest first. */
export function weekEnding(today: string): string[] {
  const end = Date.parse(`${today}T00:00:00Z`);
  return [6, 5, 4, 3, 2, 1, 0].map((ago) =>
    new Date(end - ago * 86_400_000).toISOString().slice(0, 10),
  );
}

/** "Today", or the weekday such as "Mon". */
export function dayLabel(day: string, today: string): string {
  if (day === today) return "Today";
  return new Intl.DateTimeFormat("en", { weekday: "short", timeZone: "UTC" }).format(
    new Date(`${day}T00:00:00Z`),
  );
}
