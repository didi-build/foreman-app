// The one module the screens reach Foreman through (Foreman's D-498). Behind it stands Foreman's
// service on the app's real address, and sample data everywhere else.
//
// Commands answer only whether they were taken. Every change, Didi's own messages included,
// arrives through `follow`, so the screens have one source for what they show.
import type { OverallSettings, Workspace } from "./types.js";

export type SettingsChange = Partial<
  Record<"stuckAfterMinutes" | "failedTries" | "dailySpendUsd", number> &
    Pick<OverallSettings, "paused">
>;

/** Why nothing new arrives: Didi has to sign in, or Foreman cannot be reached. */
export type Trouble = "signed-out" | "unreachable";

export interface ForemanClient {
  /**
   * Calls `onUpdate` with everything as it is now and after each change, until stopped. Calls
   * `onTrouble` when that stops working, and with `null` once it works again.
   */
  follow(
    onUpdate: (workspace: Workspace) => void,
    onTrouble?: (trouble: Trouble | null) => void,
  ): () => void;
  sendMessage(conversationId: string, text: string): Promise<void>;
  /** Approves the plan Didi saw. Refused when the plan has changed since. */
  buildPlan(workId: string, planVersion: number): Promise<void>;
  pickDesign(workId: string, option: string): Promise<void>;
  changeSettings(change: SettingsChange): Promise<void>;
  pauseProject(projectId: string, paused: boolean): Promise<void>;
  forgetMemory(projectId: string): Promise<void>;
  /** Only where there is something to sign out of. */
  signOut?(): Promise<void>;
}
