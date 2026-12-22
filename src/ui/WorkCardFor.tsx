import { WorkCard } from "../../components/work-card/WorkCard.js";
import type { Workspace } from "../workspace/types.js";
import { isPaused, projectName } from "../workspace/work.js";

/** What Didi can do with a piece of work, wherever its card shows. */
export type WorkActions = {
  onBuild: (workId: string, planVersion: number) => void;
  onChangePlan: (workId: string) => void;
  onPickDesign: (workId: string, option: string) => void;
  onOpenThread: (workId: string) => void;
};

export type WorkCardForProps = {
  workId: string;
  workspace: Workspace;
  actions: WorkActions;
  inOwnThread?: boolean;
};

/** The card of one piece of work in the workspace, connected to what Didi can do with it. */
export function WorkCardFor({
  workId,
  workspace,
  actions,
  inOwnThread = false,
}: WorkCardForProps) {
  const work = workspace.works.find(({ id }) => id === workId);
  if (work === undefined) return null;
  return (
    <WorkCard
      work={work}
      projectName={projectName(workspace, work.projectId)}
      paused={isPaused(workspace, work)}
      inOwnThread={inOwnThread}
      startsOpen={inOwnThread}
      onBuild={() => actions.onBuild(workId, work.planVersion)}
      onChange={() => actions.onChangePlan(workId)}
      onPickDesign={(option) => actions.onPickDesign(workId, option)}
      onOpenThread={() => actions.onOpenThread(workId)}
    />
  );
}
