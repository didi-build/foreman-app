// The answers to the three questions that are always there. They need no model: each is read from
// the workspace, so the sample and the live client answer them the same way.
import type { Card, Work, Workspace } from "./types.js";
import { beingBuilt, needingDidi, waitingForNextStep } from "./work.js";

type StandingAnswer = "needs-me" | "cost" | "running";

/** The question about everything that a message asks, if it does. */
function standingQuestion(text: string): StandingAnswer | null {
  if (/\b(needs?|waiting)\b.*\b(me|my)\b/i.test(text)) return "needs-me";
  if (!/\?$/.test(text)) return null;
  if (/\b(costs?|spent|spend|money)\b/i.test(text)) return "cost";
  if (/\b(running|building|going|status|progress)\b/i.test(text)) return "running";
  return null;
}

export type StandingReply = { text: string; cards: Card[] };

function countOf(count: number, none: string, one: string, many: string): string {
  return count === 0 ? none : count === 1 ? one : `${count} ${many}`;
}

const cardsOf = (works: Work[]): Card[] =>
  works.map(({ id }) => ({ kind: "work", workId: id }));

/** The answer when `text` is a question about everything, or `null` when it is not. */
export function standingReply(
  workspace: Workspace,
  text: string,
): StandingReply | null {
  const question = standingQuestion(text);
  if (question === null) return null;
  if (question === "cost") {
    return workspace.readOnly
      ? { text: "I cannot show costs here yet. They come next.", cards: [] }
      : { text: "Here is what each project used.", cards: [{ kind: "cost" }] };
  }
  if (question === "needs-me") {
    const works = needingDidi(workspace);
    return {
      text: countOf(
        works.length,
        "Nothing needs you right now.",
        "One thing needs you.",
        "things need you.",
      ),
      cards: cardsOf(works),
    };
  }
  const running = beingBuilt(workspace);
  const waiting = waitingForNextStep(workspace);
  const progress = countOf(
    running.length,
    "Nothing is building right now.",
    "One build is moving along.",
    "builds are moving along.",
  );
  return {
    text:
      waiting.length === 0
        ? progress
        : `${progress} ${countOf(
            waiting.length,
            "",
            "One build waits for its next step.",
            "builds wait for their next step.",
          )}`,
    cards: cardsOf([...running, ...waiting]),
  };
}
