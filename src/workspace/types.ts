// Everything the app shows, in the shapes the screens read. The sample client (./sample) and the
// live client (./live), which reads Foreman's service, both answer in these shapes.
import type { Persona } from "./personas.js";

export type Project = {
  id: string;
  name: string;
  /** `null` when Foreman does not say. */
  holdsPersonalData: boolean | null;
  packageRegistries: string[];
  hosting: string;
  hasFileStorage: boolean;
  /** Short notes the team keeps from past chats, or `null` when there are none. */
  memory: string | null;
};

export type TaskState = "todo" | "active" | "done";

export type Task = {
  text: string;
  state: TaskState;
  /** What the persona wrote down when it started or finished this. */
  note?: string;
};

export type Step = { title: string; persona: Persona; tasks: Task[] };

/** `planning`: being talked through. `ready`: Didi can tap "Build it". */
export type WorkStage = "planning" | "ready" | "building" | "done";

export type Request = { id: string; persona: Persona; text: string };

/** Something only Didi can answer. */
export type Need =
  /** Open requests that Didi answers outside the app for now. */
  | { kind: "requests"; requests: Request[]; answerPage: string }
  | { kind: "question"; persona: Persona; text: string }
  | { kind: "approval" }
  | { kind: "design-pick"; options: string[] };

/** One idea, from the first message to staging. Its id is also its thread's id. */
export type Work = {
  id: string;
  projectId: string;
  title: string;
  stage: WorkStage;
  /** Goes up each time the plan changes, so an approval names the plan Didi saw. */
  planVersion: number;
  /** The personas who joined, in order. */
  team: Persona[];
  settled: { persona: Persona; text: string }[];
  /** Empty until it is built. */
  steps: Step[];
  need: Need | null;
  /**
   * Whether someone is on it right now, for real work. The sample leaves it out, since there a
   * stage alone says so. Real work also has nothing under `settled` until live planning.
   */
  working?: boolean;
};

export type Choices = {
  options: string[];
  /** The index of the option the persona would pick. */
  recommended?: number;
  /** Shows a small sketch above each option. */
  sketched?: boolean;
  answered: boolean;
};

export type Card = { kind: "work"; workId: string } | { kind: "cost" };

export type Message =
  | { kind: "didi"; id: string; text: string }
  | {
      kind: "persona";
      id: string;
      persona: Persona;
      text?: string;
      choices?: Choices;
      card?: Card;
    }
  | { kind: "joined"; id: string; persona: Persona; reason: string };

export type Conversation = {
  messages: Message[];
  /** Who is writing right now. */
  typing: Persona | null;
};

export type OverallSettings = {
  paused: boolean;
  /** `null` when it is not set. */
  stuckAfterMinutes: number | null;
  failedTries: number | null;
  dailySpendUsd: number | null;
  docsSites: number;
};

export type CostEntry = {
  /** The day it was spent, as YYYY-MM-DD. */
  day: string;
  projectId: string;
  persona: Persona;
  usd: number;
};

export type DailyReport = {
  day: string;
  movedForward: number;
  waitingForDidi: number;
  spentUsd: number;
  scan: string;
};

export type LogEvent = {
  id: string;
  /** ISO 8601. */
  at: string;
  area: "run" | "github" | "system";
  level: "ok" | "warning" | "error";
  text: string;
  /** Technical facts by name, copied as they are for debugging. Never a secret. */
  details: Record<string, string>;
};

/** The main chat's id. Every other conversation is a thread with its work's id. */
export const MAIN_CHAT = "main";

export type Workspace = {
  /**
   * Real work that can be seen and not changed here yet: no messages, no "Build it", no settings,
   * and no costs, reports or log (slices 3b and later of Foreman's ADR 0126).
   */
  readOnly: boolean;
  /** Today, as YYYY-MM-DD, by the server's clock. */
  today: string;
  projects: Project[];
  /** Newest first. */
  works: Work[];
  conversations: Record<string, Conversation>;
  settings: OverallSettings;
  /** The projects whose own pause is on. */
  pausedProjectIds: string[];
  /** The last seven days. */
  costs: CostEntry[];
  /** Newest first. */
  reports: DailyReport[];
  /** Newest first. */
  log: LogEvent[];
};
