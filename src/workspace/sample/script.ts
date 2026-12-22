// What the personas say on sample data. Foreman's planning takes this file's place.
import type { Persona } from "../personas.js";
import type { Step, Work } from "../types.js";

export type ScriptedQuestion = {
  text: string;
  options: [string, string];
  /** Why the persona would pick the first option. */
  reason: string;
  sketched?: boolean;
  settles: (answer: string) => string;
};

const lowerFirst = (text: string) => text.charAt(0).toLowerCase() + text.slice(1);

export const QUESTIONS: Record<Exclude<Persona, "foreman">, ScriptedQuestion> = {
  product: {
    text: "How big should the first version be?",
    options: ["The smallest slice I can try", "The whole thing at once"],
    reason: "You find out sooner whether it helps, and the rest can follow.",
    settles: (answer) => `First version: ${lowerFirst(answer)}`,
  },
  designer: {
    text: "Which of these two feels right?",
    options: ["Right where you are", "On its own screen"],
    reason: "It is one tap less, and you keep your place.",
    sketched: true,
    settles: (answer) => `Placement: ${lowerFirst(answer)}`,
  },
  developer: {
    text: "What should happen when there is no signal?",
    options: ["Keep it and send it later", "Say it did not work"],
    reason: "Nothing you typed gets lost.",
    settles: (answer) => `No signal: ${lowerFirst(answer)}`,
  },
  quality: {
    text: "What would bother you most if it broke?",
    options: ["Losing what someone typed", "Showing something out of date"],
    reason: "It cannot be undone, so I would test it hardest.",
    settles: (answer) => `Tests hardest for: ${lowerFirst(answer)}`,
  },
};

export type Planner = keyof typeof QUESTIONS;

export const JOIN_REASONS: Record<Planner, string> = {
  product: "joined to shape the idea",
  designer: "joined to look at the screen",
  developer: "joined to work out how to build it",
  quality: "joined to check what could go wrong",
};

const TOPICS: { persona: Planner; words: RegExp }[] = [
  {
    persona: "designer",
    words: /\b(show|screen|look|design|page|button|theme|colou?r|layout|view|dark)\b/i,
  },
  {
    persona: "quality",
    words: /\b(edit|delete|undo|bug|break|wrong|safe|change|lose|losing)\b/i,
  },
  {
    persona: "developer",
    words: /\b(send|sync|save|offline|signal|fast|slow|email|notify|export|import)\b/i,
  },
];

/** Product always leads. Up to two others join when the idea touches their work. */
export function teamFor(idea: string): Planner[] {
  const others = TOPICS.filter(({ words }) => words.test(idea)).map(
    ({ persona }) => persona,
  );
  return [
    "product",
    ...(others.length > 0 ? others.slice(0, 2) : (["designer"] as const)),
  ];
}

/** Who picks up a note that is not an answer to a question. */
export function listenerFor(note: string): Planner {
  return TOPICS.find(({ words }) => words.test(note))?.persona ?? "product";
}

const LONGEST_TITLE = 52;

/** The idea's first sentence, cut at a word when long. */
export function titleFrom(idea: string): string {
  const first = (idea.split(/[.!?]\s|\n/)[0] ?? "").replace(/[.!?]$/, "");
  const title = first.charAt(0).toUpperCase() + first.slice(1);
  if (title.length <= LONGEST_TITLE) return title;
  return `${title.slice(0, LONGEST_TITLE - 2).replace(/\s+\S*$/, "")}…`;
}

/** The six steps of a build. `notes` appear as the tasks beside them start. */
export function stepsFor({ team, settled }: Pick<Work, "team" | "settled">): Step[] {
  const step = (
    title: string,
    persona: Persona,
    tasks: [text: string, note: string][],
  ): Step => ({
    title,
    persona,
    tasks: tasks.map(([text, note]) => ({ text, note, state: "todo" })),
  });
  return [
    step("Plan settled", "product", [
      [
        "Talk it through with you",
        settled[0]
          ? `${settled[0].text}. That sets the size of everything else.`
          : "Keeping it to what you asked for.",
      ],
      ["You tap Build it", "You settled it, so I am not adding anything on top."],
    ]),
    step("Split into 2 items", "product", [
      ["Read the plan", "Looking for the part that is useful by itself."],
      [
        "Look at the code it touches",
        "The saving part and the screen do not depend on each other.",
      ],
      [
        "Write two small items",
        "Two items, so the first can ship even if the second needs a change.",
      ],
    ]),
    team.includes("designer")
      ? step("Design the screen", "designer", [
          ["Draw two versions", "One keeps your place, the other gives it more room."],
          [
            "Check both on a phone, light and dark",
            "The second one gets tight at large text sizes, so I gave it a second line.",
          ],
          ["You pick one", "Both work. This one is about taste, so it is yours."],
        ])
      : step("Check the screens", "developer", [
          [
            "Look for anything that changes on screen",
            "No new screen here, so there is nothing to draw first.",
          ],
        ]),
    step("Build it", "developer", [
      [
        "Write the tests first",
        "Starting with the case that would hurt most if it broke.",
      ],
      ["Make the change", "There is already a save helper here, so I am reusing it."],
      ["Open the pull request", "Small enough to read in one go."],
    ]),
    step("Review it", "quality", [
      ["Read the change", "It matches the plan. Now I want to see it working."],
      [
        "Use it in a real browser",
        "Tapping twice quickly, going back, and turning the signal off.",
      ],
      ["Try to break it", "Nothing was lost in any of those, so it passes."],
    ]),
    step("Put it on staging", "foreman", [
      ["Merge it", "Every check is green on the last commit."],
      [
        "Open the staging page and check it",
        "The page answers and shows the new version.",
      ],
    ]),
  ];
}

export const DESIGN_STEP = 2;

/** The steps with the first `doneTasks` tasks done and the next one active. */
export function atTask(steps: Step[], doneTasks: number): Step[] {
  let index = 0;
  return steps.map((step) => ({
    ...step,
    tasks: step.tasks.map((task) => {
      const place = index++;
      const state =
        place < doneTasks ? "done" : place === doneTasks ? "active" : "todo";
      return { ...task, state };
    }),
  }));
}

export type StandingAnswer = "needs-me" | "cost" | "running";

/** The question about everything that a message asks, if it does. */
export function standingQuestion(text: string): StandingAnswer | null {
  if (/\b(needs?|waiting)\b.*\b(me|my)\b/i.test(text)) return "needs-me";
  if (!/\?$/.test(text)) return null;
  if (/\b(costs?|spent|spend|money)\b/i.test(text)) return "cost";
  if (/\b(running|building|going|status|progress)\b/i.test(text)) return "running";
  return null;
}
