// The sample Council: a fixed set of questions that fills in the plan from Didi's answers, with no
// model behind it. Pure, so a chat's next state depends only on its state and the reply.
import { editByCouncil } from "../plan.js";
import type { ChatEntry, Choice, PlanDraft, PlanEdit } from "../types.js";

type NewEntry = ChatEntry extends infer Entry
  ? Entry extends ChatEntry
    ? Omit<Entry, "id">
    : never
  : never;

export type CouncilTurn = {
  entries: NewEntry[];
  plan: PlanDraft;
  ready: boolean;
};

type Question = {
  prompt: string;
  choices: Choice[];
  /** How the answer, a choice's label or Didi's own words, changes the plan. */
  edit: (answer: string, plan: PlanDraft) => PlanEdit;
};

const QUESTIONS: Question[] = [
  {
    prompt: "What should this make better first?",
    choices: [
      { id: "daily-use", label: "My own day with Foreman", recommended: true },
      { id: "visitors", label: "The experience of people who use the project" },
      { id: "foundations", label: "How easy the project is to build on" },
    ],
    edit: (answer) => ({ part: "direction", value: answer }),
  },
  {
    prompt: "How big should the first version be?",
    choices: [
      { id: "slice", label: "The smallest slice I can try", recommended: true },
      { id: "whole", label: "The whole thing in one plan" },
      { id: "design", label: "Only a design I can react to" },
    ],
    edit: (answer, plan) => ({
      part: "plan",
      value: `${plan.plan}\n\nFirst version: ${answer}`,
    }),
  },
  {
    prompt: "Do you want to approve anything before it is built?",
    choices: [
      { id: "no", label: "No, go ahead when the checks pass", recommended: true },
      { id: "yes", label: "Yes, show me the design first" },
    ],
    edit: (answer) => ({ part: "needsDidi", value: !/^no\b/i.test(answer) }),
  },
];

const TITLE_LENGTH = 60;

/** The first sentence or line of the idea, cut at a word. */
export function titleFrom(idea: string): string {
  const first = idea
    .split(/[.!?]\s|\n/, 1)[0]!
    .trim()
    .replace(/[.!?]$/, "");
  if (first.length <= TITLE_LENGTH) return first;
  return `${first.slice(0, TITLE_LENGTH).replace(/\s+\S*$/, "")}…`;
}

function ask(question: Question): NewEntry {
  return { kind: "question", prompt: question.prompt, choices: question.choices };
}

function openingTurn(plan: PlanDraft, idea: string): CouncilTurn {
  const titled = editByCouncil(plan, { part: "title", value: titleFrom(idea) });
  return {
    entries: [
      {
        kind: "council",
        text: "I have started the plan card with your idea. A few questions will fill in the rest.",
        lookedAt: ["the product direction", "past plans", "the repo map"],
      },
      ask(QUESTIONS[0]!),
    ],
    plan: editByCouncil(titled, { part: "plan", value: idea }),
    ready: false,
  };
}

function lateNoteTurn(plan: PlanDraft, note: string): CouncilTurn {
  const next = editByCouncil(plan, { part: "plan", value: `${plan.plan}\n\n${note}` });
  const text =
    next === plan
      ? "You wrote the plan part by hand, so I left it as it is. Open the plan card to change it."
      : "I added that to the plan.";
  return { entries: [{ kind: "council", text }], plan: next, ready: true };
}

/** The Council's turn after Didi's reply number `replyCount`, counted from 1. */
export function nextTurn(
  plan: PlanDraft,
  replyCount: number,
  reply: string,
): CouncilTurn {
  if (replyCount === 1) return openingTurn(plan, reply);
  const answered = QUESTIONS[replyCount - 2];
  if (answered === undefined) return lateNoteTurn(plan, reply);

  const next = editByCouncil(plan, answered.edit(reply, plan));
  const following = QUESTIONS[replyCount - 1];
  if (following !== undefined) {
    return { entries: [ask(following)], plan: next, ready: false };
  }
  const text =
    "That is all I need. Check the plan card, change anything that is off, then submit it.";
  return { entries: [{ kind: "council", text }], plan: next, ready: true };
}
