// Everything the app shows, in the shapes the screens read. Foreman's server side (ADR 0125 in the
// foreman repository) will answer in these shapes; today the sample client does (./sample).
import type { Persona } from "./personas.js";

export type Project = {
  id: string;
  name: string;
  holdsPersonalData: boolean;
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

/** Something only Didi can answer. */
export type Need =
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
  stuckAfterMinutes: number;
  failedTries: number;
  dailySpendUsd: number;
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
