// What a planning chat is, as the screens see it. The chat's server side (Foreman's ADR 0115
// decision 5) will answer in these shapes; today the sample client does (./sample/sample-client.ts).

export type Project = {
  slug: string;
  purpose: string;
};

/** The four parts of a plan (Foreman's ADR 0116 decision 3). */
export type PlanParts = {
  title: string;
  plan: string;
  direction: string;
  /** `null` until it is decided. */
  needsDidi: boolean | null;
};

export type PlanPart = keyof PlanParts;

export type PlanDraft = PlanParts & {
  /** Parts Didi wrote by hand: the Council leaves them as written. */
  editedByHand: PlanPart[];
};

export type PlanEdit =
  | { part: "title" | "plan" | "direction"; value: string }
  | { part: "needsDidi"; value: boolean };

export type Choice = {
  id: string;
  label: string;
  recommended?: boolean;
};

export type ChatEntry =
  | { kind: "council"; id: string; text: string; lookedAt?: string[] }
  | { kind: "question"; id: string; prompt: string; choices: Choice[] }
  | { kind: "didi"; id: string; text: string };

export type Milestone = {
  id: string;
  text: string;
  state: "done" | "stuck" | "needs-didi";
};

/** `shaping`: questions are open. `ready`: the plan can be submitted. `submitted`: it was. */
export type ChatStage = "shaping" | "ready" | "submitted";

export type Conversation = {
  id: string;
  projectSlug: string;
  stage: ChatStage;
  /** The Council is reading or writing its next message. */
  councilIsWorking: boolean;
  entries: ChatEntry[];
  plan: PlanDraft;
  milestones: Milestone[];
  costUsd: number;
};

export type ChatSummary = {
  id: string;
  projectSlug: string;
  title: string;
  stage: ChatStage;
  /** Something in this chat waits for Didi. */
  needsDidi: boolean;
};
