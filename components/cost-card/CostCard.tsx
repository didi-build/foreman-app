import { formatUsd } from "../../src/workspace/costs.js";
import { BarList } from "../bar-list/BarList.js";
import "../tokens.css";
import "./CostCard.css";

export type CostCardProps = {
  totalUsd: number;
  byProject: { name: string; usd: number }[];
};

/** What this week cost, in total and per project. */
export function CostCard({ totalUsd, byProject }: CostCardProps) {
  return (
    <section className="cost-card">
      <h2>
        This week <span>{formatUsd(totalUsd)}</span>
      </h2>
      <BarList
        bars={byProject.map(({ name, usd }) => ({
          label: name,
          value: usd,
          text: formatUsd(usd),
        }))}
      />
    </section>
  );
}
