// The chat on sample data: kept in memory and gone on reload, with scripted Council replies.
import type { ChatClient } from "../client.js";
import { editByDidi, EMPTY_PLAN } from "../plan.js";
import type { ChatSummary, Conversation } from "../types.js";
import {
  SAMPLE_MILESTONES,
  SAMPLE_PROJECTS,
  SAMPLE_SUBMITTED_CHAT,
} from "./sample-data.js";
import { nextTurn } from "./script.js";

const COST_PER_TURN_USD = 0.06;

export type SamplePace = {
  /** How long the Council takes to answer. */
  councilMs: number;
  /** The time between a submitted plan's milestones. */
  milestoneMs: number;
};

const PHONE_PACE: SamplePace = { councilMs: 900, milestoneMs: 1800 };

const wait = (ms: number) => new Promise<void>((done) => setTimeout(done, ms));

function summaryOf(chat: Conversation): ChatSummary {
  return {
    id: chat.id,
    projectSlug: chat.projectSlug,
    title: chat.plan.title === "" ? "Untitled plan" : chat.plan.title,
    stage: chat.stage,
    needsDidi: chat.milestones.at(-1)?.state === "needs-didi",
  };
}

export function createSampleChatClient(pace: SamplePace = PHONE_PACE): ChatClient {
  const chats = new Map([[SAMPLE_SUBMITTED_CHAT.id, SAMPLE_SUBMITTED_CHAT]]);
  const followers = new Map<string, Set<(chat: Conversation) => void>>();
  let lastId = 0;
  const newId = (kind: string) => `${kind}-${++lastId}`;

  function chatOf(chatId: string): Conversation {
    const chat = chats.get(chatId);
    if (chat === undefined) throw new Error("There is no such chat");
    return chat;
  }

  function update(chatId: string, change: Partial<Conversation>) {
    const next = { ...chatOf(chatId), ...change };
    chats.set(chatId, next);
    followers.get(chatId)?.forEach((onUpdate) => onUpdate(next));
  }

  async function answer(chatId: string, reply: string) {
    await wait(pace.councilMs);
    const chat = chatOf(chatId);
    const replyCount = chat.entries.filter(({ kind }) => kind === "didi").length;
    const turn = nextTurn(chat.plan, replyCount, reply);
    const entries = turn.entries.map((entry) => ({ ...entry, id: newId("entry") }));
    update(chatId, {
      councilIsWorking: false,
      entries: [...chat.entries, ...entries],
      plan: turn.plan,
      stage: turn.ready ? "ready" : "shaping",
      costUsd: chat.costUsd + COST_PER_TURN_USD,
    });
  }

  async function reachMilestones(chatId: string) {
    for (const text of SAMPLE_MILESTONES) {
      const { milestones } = chatOf(chatId);
      update(chatId, {
        milestones: [...milestones, { id: newId("milestone"), text, state: "done" }],
      });
      await wait(pace.milestoneMs);
    }
  }

  return {
    async listProjects() {
      return SAMPLE_PROJECTS;
    },

    async listChats() {
      return [...chats.values()]
        .filter(({ entries }) => entries.length > 0)
        .map(summaryOf)
        .reverse();
    },

    async startChat(projectSlug) {
      const id = newId("chat");
      chats.set(id, {
        id,
        projectSlug,
        stage: "shaping",
        councilIsWorking: false,
        entries: [],
        plan: EMPTY_PLAN,
        milestones: [],
        costUsd: 0,
      });
      return id;
    },

    async sendReply(chatId, text) {
      const chat = chatOf(chatId);
      if (chat.stage === "submitted") throw new Error("The plan is already submitted");
      if (chat.councilIsWorking) throw new Error("The Council is still answering");
      update(chatId, {
        councilIsWorking: true,
        entries: [...chat.entries, { kind: "didi", id: newId("entry"), text }],
      });
      void answer(chatId, text);
    },

    async editPlan(chatId, edit) {
      const chat = chatOf(chatId);
      if (chat.stage === "submitted") throw new Error("The plan is already submitted");
      update(chatId, { plan: editByDidi(chat.plan, edit) });
    },

    async submitPlan(chatId) {
      const chat = chatOf(chatId);
      if (chat.stage !== "ready" || chat.councilIsWorking) {
        throw new Error("The plan is not ready to submit");
      }
      update(chatId, { stage: "submitted" });
      void reachMilestones(chatId);
    },

    follow(chatId, onUpdate) {
      onUpdate(chats.get(chatId) ?? null);
      const following = followers.get(chatId) ?? new Set();
      followers.set(chatId, following.add(onUpdate));
      return () => following.delete(onUpdate);
    },
  };
}
