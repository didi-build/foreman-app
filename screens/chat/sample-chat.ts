// One sample chat, cut at the points the chat screens show.
import { EMPTY_PLAN } from "../../src/chat/plan.js";
import type { ChatEntry, Conversation } from "../../src/chat/types.js";

export const ignore = () => {};

const IDEA: ChatEntry[] = [
  {
    kind: "didi",
    id: "1",
    text: "Let me see what a plan costs before I submit it. I want one number, not a table.",
  },
  {
    kind: "council",
    id: "2",
    text: "I have started the plan card with your idea. A few questions will fill in the rest.",
    lookedAt: ["the product direction", "past plans", "the repo map"],
  },
  {
    kind: "question",
    id: "3",
    prompt: "What should this make better first?",
    choices: [
      { id: "a", label: "My own day with Foreman", recommended: true },
      { id: "b", label: "The experience of people who use the project" },
    ],
  },
  { kind: "didi", id: "4", text: "My own day with Foreman" },
  {
    kind: "question",
    id: "5",
    prompt: "How big should the first version be?",
    choices: [
      { id: "a", label: "The smallest slice I can try", recommended: true },
      { id: "b", label: "The whole thing in one plan" },
      { id: "c", label: "Only a design I can react to" },
    ],
  },
];

const base: Conversation = {
  id: "sample",
  projectSlug: "foreman-app",
  stage: "shaping",
  councilIsWorking: false,
  entries: [],
  plan: EMPTY_PLAN,
  milestones: [],
  costUsd: 0,
};

export const emptyChat = base;

export const chatInProgress: Conversation = {
  ...base,
  entries: IDEA,
  plan: {
    ...EMPTY_PLAN,
    title: "Let me see what a plan costs before I submit it",
    plan: "Let me see what a plan costs before I submit it. I want one number, not a table.",
    direction: "My own day with Foreman",
  },
  costUsd: 0.12,
};

export const chatReady: Conversation = {
  ...chatInProgress,
  stage: "ready",
  entries: [
    ...IDEA,
    { kind: "didi", id: "6", text: "The smallest slice I can try" },
    {
      kind: "council",
      id: "7",
      text: "That is all I need. Check the plan card, change anything that is off, then submit it.",
    },
  ],
  plan: {
    ...chatInProgress.plan,
    title: "Show a plan's likely cost",
    needsDidi: false,
    editedByHand: ["title"],
  },
  costUsd: 0.24,
};

export const chatSubmitted: Conversation = {
  ...chatReady,
  stage: "submitted",
  milestones: [
    { id: "m1", text: "Plan submitted", state: "done" },
    { id: "m2", text: "Accepted by the Council", state: "done" },
    { id: "m3", text: "Split into 2 items by Triage", state: "done" },
    { id: "m4", text: "Item 1 of 2 failed its checks twice", state: "stuck" },
  ],
};
