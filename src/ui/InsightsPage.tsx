import { useState } from "react";
import { BarList } from "../../components/bar-list/BarList.js";
import { ExpandCard } from "../../components/expand-card/ExpandCard.js";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import {
  SettingsGroup,
  ValueRow,
} from "../../components/settings-group/SettingsGroup.js";
import { TabSwitch } from "../../components/tab-switch/TabSwitch.js";
import {
  costBy,
  dayLabel,
  formatUsd,
  totalCost,
  weekEnding,
} from "../workspace/costs.js";
import { PERSONA_NAMES, type Persona } from "../workspace/personas.js";
import type { DailyReport, Workspace } from "../workspace/types.js";
import { projectName } from "../workspace/work.js";
import "./pages.css";
import { ProjectFilter } from "./ProjectFilter.js";

export type InsightsPageProps = {
  workspace: Workspace;
  startsOpen?: boolean;
  onClose: () => void;
};

const COST_VIEWS = [
  { value: "day", label: "By day" },
  { value: "persona", label: "By persona" },
  { value: "project", label: "By project" },
] as const;

type CostView = (typeof COST_VIEWS)[number]["value"];

const PERSONAS: Persona[] = ["developer", "quality", "designer", "product", "foreman"];

function CostDetails({
  workspace,
  projectId,
}: {
  workspace: Workspace;
  projectId?: string;
}) {
  const [view, setView] = useState<CostView>("day");
  const { today, projects } = workspace;
  const costs = workspace.costs.filter(
    (entry) => projectId === undefined || entry.projectId === projectId,
  );
  const bar = (label: string, usd: number, persona?: Persona) => ({
    label,
    value: usd,
    text: formatUsd(usd),
    persona,
  });
  const bars = {
    day: () =>
      costBy(costs, "day", weekEnding(today)).map(({ key, usd }) =>
        bar(dayLabel(key, today), usd),
      ),
    persona: () =>
      costBy(costs, "persona", PERSONAS)
        .filter(({ usd }) => usd > 0)
        .map(({ key, usd }) => bar(PERSONA_NAMES[key], usd, key)),
    project: () =>
      costBy(
        costs,
        "projectId",
        projects.map(({ id }) => id),
      ).map(({ key, usd }) => bar(projectName(workspace, key), usd)),
  };
  return (
    <>
      <TabSwitch
        label="Show costs"
        options={[...COST_VIEWS]}
        value={view}
        onChange={setView}
      />
      <BarList bars={bars[view]()} />
      <p className="page-note">
        Counts the work of the team. Hosting is not counted yet.
      </p>
    </>
  );
}

function ReportRows({ report, today }: { report: DailyReport; today: string }) {
  return (
    <SettingsGroup title={`${dayLabel(report.day, today)}, 6:00 AM`}>
      <ValueRow label="Moved forward" value={String(report.movedForward)} />
      <ValueRow label="Waiting for you" value={String(report.waitingForDidi)} />
      <ValueRow label="Spent" value={formatUsd(report.spentUsd)} />
      <ValueRow label="Scan" value={report.scan} />
    </SettingsGroup>
  );
}

/** Costs and the daily report. Scans, model tests and metrics follow (Foreman's ADR 0125). */
export function InsightsPage({
  workspace,
  startsOpen = false,
  onClose,
}: InsightsPageProps) {
  const [projectId, setProjectId] = useState<string>();
  const { costs, reports, today } = workspace;
  const total = totalCost(
    costs.filter((entry) => projectId === undefined || entry.projectId === projectId),
  );
  const latest = reports[0];
  return (
    <div className="page">
      <PageHeader
        title="Insights"
        start={{ icon: "back", label: "Back to the chat", onClick: onClose }}
      />
      <main className="page-body">
        <ProjectFilter
          workspace={workspace}
          projectId={projectId}
          onFilter={setProjectId}
        />
        <ExpandCard
          title="Costs"
          headline={formatUsd(total)}
          detail="this week"
          startsOpen={startsOpen}
        >
          <CostDetails workspace={workspace} projectId={projectId} />
        </ExpandCard>
        <ExpandCard
          title="Daily report"
          headline={latest ? `${latest.movedForward} moved forward` : "None yet"}
          detail={latest ? `${dayLabel(latest.day, today)}, all projects` : ""}
        >
          {reports.map((report) => (
            <ReportRows key={report.day} report={report} today={today} />
          ))}
        </ExpandCard>
        <p className="page-note">
          Scans and model tests come next, then metrics once Foreman works them out.
        </p>
      </main>
    </div>
  );
}
