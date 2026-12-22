// The client for Foreman's service, on the app's own address under /api/app (Foreman's ADR 0126).
// It asks for everything every few seconds while the app is on screen, and stops while it is not.
// An unchanged answer is an empty 304. Nothing can be changed through it yet except signing out.
import type { ForemanClient, Trouble } from "../client.js";
import { standingReply } from "../standing-answers.js";
import type { Workspace } from "../types.js";
import { liveWorkspace, type Asked, type ServiceWorkspace } from "./live-workspace.js";

const API = "/api/app";
export const SIGN_IN_URL = `${API}/sign-in/google`;
export const ASK_EVERY_MS = 5_000;
const GIVE_UP_AFTER_MS = 15_000;

type Follower = {
  onUpdate: (workspace: Workspace) => void;
  onTrouble?: (trouble: Trouble | null) => void;
};

const notYet = () => Promise.reject(new Error("Foreman cannot take this yet"));

export function createLiveClient(): ForemanClient {
  const followers = new Set<Follower>();
  let sent: ServiceWorkspace | null = null;
  let tag: string | null = null;
  let trouble: Trouble | null = null;
  let asked: Asked[] = [];
  let timer: ReturnType<typeof setTimeout> | undefined;
  let asking = false;
  /** Goes up on sign-out, so an answer that was on its way is not shown after it. */
  let visit = 0;

  function show() {
    if (sent === null) return;
    const workspace = liveWorkspace(sent, asked);
    for (const { onUpdate } of followers) onUpdate(workspace);
  }

  function setTrouble(next: Trouble | null) {
    if (next === trouble) return;
    trouble = next;
    for (const { onTrouble } of followers) onTrouble?.(next);
  }

  function forget() {
    sent = null;
    tag = null;
    asked = [];
  }

  async function askOnce() {
    const asker = visit;
    let response: Response;
    try {
      response = await fetch(`${API}/workspace`, {
        cache: "no-store",
        headers: tag === null ? {} : { "if-none-match": tag },
        signal: AbortSignal.timeout(GIVE_UP_AFTER_MS),
      });
      const body = response.status === 200 ? await response.json() : null;
      if (asker !== visit) return;
      if (body !== null) {
        sent = body as ServiceWorkspace;
        tag = response.headers.get("etag");
        show();
      }
    } catch {
      if (asker !== visit) return;
      return setTrouble("unreachable");
    }
    if (response.status === 401) {
      forget();
      return setTrouble("signed-out");
    }
    setTrouble(
      response.status === 200 || response.status === 304 ? null : "unreachable",
    );
  }

  /** Asks now and then again and again, while someone follows and the app is on screen. */
  async function ask() {
    clearTimeout(timer);
    if (asking || followers.size === 0 || document.hidden) return;
    asking = true;
    await askOnce();
    asking = false;
    // Signing in loads the app again, so there is nothing to ask until then.
    if (trouble !== "signed-out") timer = setTimeout(() => void ask(), ASK_EVERY_MS);
  }

  const onVisible = () => void ask();

  return {
    follow(onUpdate, onTrouble) {
      const follower: Follower = { onUpdate, onTrouble };
      if (followers.size === 0)
        document.addEventListener("visibilitychange", onVisible);
      followers.add(follower);
      if (sent !== null) onUpdate(liveWorkspace(sent, asked));
      if (trouble !== null) onTrouble?.(trouble);
      void ask();
      return () => {
        followers.delete(follower);
        if (followers.size > 0) return;
        clearTimeout(timer);
        document.removeEventListener("visibilitychange", onVisible);
      };
    },

    async sendMessage(conversationId, text) {
      const reply = sent && standingReply(liveWorkspace(sent, asked), text);
      if (!reply) return notYet();
      asked = [...asked, { conversationId, text, reply }];
      show();
    },

    async signOut() {
      const response = await fetch(`${API}/sign-out`, { method: "POST" });
      if (!response.ok && response.status !== 401) throw new Error("Not signed out");
      clearTimeout(timer);
      visit += 1;
      forget();
      setTrouble("signed-out");
    },

    buildPlan: notYet,
    pickDesign: notYet,
    changeSettings: notYet,
    pauseProject: notYet,
    forgetMemory: notYet,
  };
}
