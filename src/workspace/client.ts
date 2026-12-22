// The one module the screens reach Foreman through (Foreman's D-498). Sample data stands behind it
// now, and Foreman's service under /api takes its place without a screen changing.
//
// Commands answer only whether they were taken. Every change, Didi's own messages included,
// arrives through `follow`, so the screens have one source for what they show.
import type { OverallSettings, Workspace } from "./types.js";

export type SettingsChange = Partial<
  Pick<
    OverallSettings,
    "paused" | "stuckAfterMinutes" | "failedTries" | "dailySpendUsd"
  >
>;

export interface ForemanClient {
  /** Calls `onUpdate` with everything as it is now and after each change, until stopped. */
  follow(onUpdate: (workspace: Workspace) => void): () => void;
  sendMessage(conversationId: string, text: string): Promise<void>;
  /** Approves the plan Didi saw. Refused when the plan has changed since. */
  buildPlan(workId: string, planVersion: number): Promise<void>;
  pickDesign(workId: string, option: string): Promise<void>;
  changeSettings(change: SettingsChange): Promise<void>;
  pauseProject(projectId: string, paused: boolean): Promise<void>;
  forgetMemory(projectId: string): Promise<void>;
}
