// What a piece of work says about itself: pure answers the screens and the sample client share.
import { PERSONA_NAMES, type Persona } from "./personas.js";
import type { Step, TaskState, Work, Workspace } from "./types.js";

export type WorkStatus = {
  /** One line: what is happening now, or what it waits for. */
  text: string;
  /** Whose face goes beside it. */
  persona: Persona;
  /** Someone is working on it at this moment. */
  active: boolean;
  /** "Step 3 of 6", "Planning" or "Done". */
  phase: string;
  /** 0 to 1, or `null` when it is not being built. */
  progress: number | null;
};

export function stepState(step: Step): TaskState {
  if (step.tasks.every(({ state }) => state === "done")) return "done";
  return step.tasks.every(({ state }) => state === "todo") ? "todo" : "active";
}

export function isPaused(workspace: Workspace, work: Work): boolean {
  return (
    workspace.settings.paused || workspace.pausedProjectIds.includes(work.projectId)
  );
}

function progressOf(work: Work): number {
  const tasks = work.steps.flatMap((step) => step.tasks);
  return tasks.filter(({ state }) => state === "done").length / (tasks.length || 1);
}

/** What a build waits for from Didi, or `null` when it waits for nothing. */
function waitingText(need: Work["need"]): string | null {
  if (need === null) return null;
  return need.kind === "design-pick" ? "Two designs, you pick one" : "Waiting for you";
}

function buildStatus(work: Work, paused: boolean): WorkStatus {
  const idle = work.working === false;
  if (work.steps.length === 0) {
    return {
      text: waitingText(work.need) ?? "Splitting it into steps",
      persona: "product",
      active: !work.need && !paused && !idle,
      phase: "Building",
      progress: 0,
    };
  }
  const index = work.steps.findIndex((step) => stepState(step) !== "done");
  const step = work.steps[index];
  const task = step?.tasks.find(({ state }) => state !== "done");
  const now = task === undefined ? "Finishing up" : task.text;
  const waiting = waitingText(work.need);
  return {
    text: waiting ?? (paused ? "Paused" : idle ? `Waiting. Next: ${now}` : now),
    persona: step?.persona ?? "foreman",
    active: waiting === null && !paused && !idle,
    phase:
      step === undefined ? "Building" : `Step ${index + 1} of ${work.steps.length}`,
    progress: progressOf(work),
  };
}

function planningText({ need, working }: Work): string {
  if (need?.kind === "requests") return "Waiting for you";
  if (working === undefined) return "Talking it through";
  return working ? "The team is looking at it" : "Waiting for the team";
}

export function statusOf(work: Work, paused: boolean): WorkStatus {
  const still = { active: false, progress: null };
  switch (work.stage) {
    case "planning":
      return work.need?.kind === "question"
        ? {
            ...still,
            text: `${PERSONA_NAMES[work.need.persona]} asks: ${work.need.text}`,
            persona: work.need.persona,
            phase: "Planning",
          }
        : {
            ...still,
            text: planningText(work),
            persona: "product",
            phase: "Planning",
          };
    case "ready":
      return {
        ...still,
        text: "The plan is ready for your OK",
        persona: "foreman",
        phase: "Planning",
      };
    case "done":
      return {
        ...still,
        text: "Done and on staging",
        persona: "foreman",
        phase: "Done",
      };
    case "building":
      return buildStatus(work, paused);
  }
}

export function needingDidi(workspace: Workspace, projectId?: string): Work[] {
  return workspace.works.filter(
    (work) =>
      work.need !== null && (projectId === undefined || work.projectId === projectId),
  );
}

export function beingBuilt(workspace: Workspace): Work[] {
  return workspace.works.filter(
    ({ stage, need, working }) => stage === "building" && !need && working !== false,
  );
}

/** Builds that nobody is on right now and that do not wait for Didi either. */
export function waitingForNextStep(workspace: Workspace): Work[] {
  return workspace.works.filter(
    ({ stage, need, working }) => stage === "building" && !need && working === false,
  );
}

export function projectName(workspace: Workspace, projectId: string): string {
  return workspace.projects.find(({ id }) => id === projectId)?.name ?? projectId;
}
