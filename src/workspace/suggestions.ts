// The pills above the message box: the likeliest next steps first, then the three questions that
// are always there (Didi's pick, 2026-12-22), then an idea to start from.
import { PERSONA_NAMES } from "./personas.js";
import { MAIN_CHAT, type Need, type Work, type Workspace } from "./types.js";
import { needingDidi } from "./work.js";

export type Suggestion = { label: string; accessibleLabel?: string } & (
  | { kind: "say" }
  | { kind: "open"; workId: string }
  | { kind: "build"; workId: string; planVersion: number }
);

export const STANDING_QUESTIONS = [
  "What needs me?",
  "What is running?",
  "What did it cost?",
];

const FIRST_IDEA = "Let people edit a form answer after sending it";
const MOST_NEXT_STEPS = 2;
/** What moves work soonest comes first. */
const URGENCY: Record<Need["kind"], number> = {
  "design-pick": 0,
  requests: 1,
  approval: 2,
  question: 3,
};

function openLabel(need: Need): string {
  switch (need.kind) {
    case "design-pick":
      return "Pick a design";
    case "requests":
      return "Answer a request";
    case "approval":
      return "Review the plan";
    case "question":
      return `Answer ${PERSONA_NAMES[need.persona]}`;
  }
}

function forMainChat(workspace: Workspace): Suggestion[] {
  return needingDidi(workspace)
    .flatMap(({ id, title, need }) => (need ? [{ id, title, need }] : []))
    .sort((a, b) => URGENCY[a.need.kind] - URGENCY[b.need.kind])
    .slice(0, MOST_NEXT_STEPS)
    .map(({ id, title, need }) => ({
      kind: "open",
      workId: id,
      label: openLabel(need),
      accessibleLabel: `${openLabel(need)}: ${title}`,
    }));
}

function forThread({ id, stage, need, planVersion }: Work): Suggestion[] {
  if (need?.kind === "question")
    return [{ kind: "say", label: "What would you pick?" }];
  if (need?.kind === "approval") {
    return [{ kind: "build", workId: id, planVersion, label: "Build it" }];
  }
  if (need) return [{ kind: "say", label: "Which one do you recommend?" }];
  return stage === "building" ? [{ kind: "say", label: "How far along is this?" }] : [];
}

export function suggestionsFor(
  workspace: Workspace,
  conversationId: string,
): Suggestion[] {
  const standing: Suggestion[] = STANDING_QUESTIONS.map((label) => ({
    kind: "say",
    label,
  }));
  // Nobody could answer more than these yet.
  if (workspace.readOnly) {
    return conversationId === MAIN_CHAT
      ? [...forMainChat(workspace), ...standing]
      : standing;
  }
  if (conversationId !== MAIN_CHAT) {
    const work = workspace.works.find(({ id }) => id === conversationId);
    return [...(work ? forThread(work) : []), ...standing];
  }
  return [...forMainChat(workspace), ...standing, { kind: "say", label: FIRST_IDEA }];
}
