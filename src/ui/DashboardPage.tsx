import { useState } from "react";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import { TabSwitch } from "../../components/tab-switch/TabSwitch.js";
import type { Work, Workspace } from "../workspace/types.js";
import { needingDidi } from "../workspace/work.js";
import { ProjectFilter } from "./ProjectFilter.js";
import "./pages.css";
import { WorkCardFor, type WorkActions } from "./WorkCardFor.js";

export type DashboardView = "needs-me" | "list" | "board";

export type DashboardPageProps = {
  workspace: Workspace;
  /** One project, or every project when there is none. */
  projectId?: string;
  /** The view it opens on: what needs Didi, or the list for one project. */
  startsOn?: DashboardView;
  actions: WorkActions;
  error?: string;
  onFilter: (projectId?: string) => void;
  onOpenSettings: () => void;
  onClose: () => void;
};

type Group = { title: string; works: Work[] };

function groupWorks(works: Work[]): Group[] {
  const idle = works.filter(({ need }) => need === null);
  return [
    { title: "Needs me", works: works.filter(({ need }) => need !== null) },
    { title: "Planning", works: idle.filter(({ stage }) => stage === "planning") },
    { title: "Building", works: idle.filter(({ stage }) => stage === "building") },
    { title: "Done", works: idle.filter(({ stage }) => stage === "done") },
  ].filter(({ works: each }) => each.length > 0);
}

/** Every piece of work: what needs Didi, a list, or a board. */
export function DashboardPage({
  workspace,
  projectId,
  startsOn = projectId === undefined ? "needs-me" : "list",
  actions,
  error,
  onFilter,
  onOpenSettings,
  onClose,
}: DashboardPageProps) {
  const [view, setView] = useState<DashboardView>(startsOn);
  const works = workspace.works.filter(
    (work) => projectId === undefined || work.projectId === projectId,
  );
  const cards = (shown: Work[]) =>
    shown.map(({ id }) => (
      <WorkCardFor key={id} workId={id} workspace={workspace} actions={actions} />
    ));
  const waiting = works.filter(({ need }) => need !== null);

  return (
    <div className="page">
      <PageHeader
        title="Dashboard"
        start={{ icon: "back", label: "Back to the chat", onClick: onClose }}
        end={{
          icon: "settings",
          label: projectId === undefined ? "Settings" : "Project settings",
          onClick: onOpenSettings,
        }}
      />
      <main className="page-body">
        <TabSwitch
          label="View"
          options={[
            {
              value: "needs-me",
              label: "Needs me",
              count: needingDidi(workspace, projectId).length,
            },
            { value: "list", label: "List" },
            { value: "board", label: "Board" },
          ]}
          value={view}
          onChange={setView}
        />
        <ProjectFilter
          workspace={workspace}
          projectId={projectId}
          showsNeeds
          onFilter={onFilter}
        />
        {error !== undefined && (
          <p className="page-error" role="alert">
            {error}
          </p>
        )}
        {view === "needs-me" && cards(waiting)}
        {view === "needs-me" && waiting.length === 0 && (
          <div className="page-empty">
            <h2>Nothing needs you</h2>
            <p>When something does, it shows here and in the chat.</p>
          </div>
        )}
        {view === "list" &&
          groupWorks(works).map(({ title, works: each }) => (
            <section key={title} className="page-group">
              <h2>{title}</h2>
              {cards(each)}
            </section>
          ))}
        {view === "board" && (
          <div className="board">
            {groupWorks(works).map(({ title, works: each }) => (
              <section key={title} className="board-column">
                <h2>
                  {title} {each.length}
                </h2>
                {cards(each)}
              </section>
            ))}
          </div>
        )}
      </main>
    </div>
  );
}
