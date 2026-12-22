// The sample workspace: made-up work, costs, reports and log lines around the given moment.
import { weekEnding } from "../costs.js";
import type { Persona } from "../personas.js";
import {
  MAIN_CHAT,
  type Conversation,
  type CostEntry,
  type LogEvent,
  type Message,
  type Project,
  type Work,
  type Workspace,
} from "../types.js";
import { atTask, stepsFor } from "./script.js";

export const SAMPLE_PROJECTS: Project[] = [
  {
    id: "foreman-app",
    name: "foreman-app",
    holdsPersonalData: true,
    packageRegistries: ["npm"],
    hosting: "Cloudflare",
    hasFileStorage: false,
    memory: "You prefer the smallest first version. Costs are shown in small print.",
  },
  {
    id: "form-trial",
    name: "form-trial",
    holdsPersonalData: true,
    packageRegistries: ["npm"],
    hosting: "Cloudflare",
    hasFileStorage: false,
    memory: "You already decided against accounts for visitors.",
  },
  {
    id: "launchpad",
    name: "launchpad",
    holdsPersonalData: false,
    packageRegistries: [],
    hosting: "Cloudflare",
    hasFileStorage: false,
    memory: null,
  },
];

const PERSONA_SHARE: [Persona, number][] = [
  ["developer", 0.46],
  ["quality", 0.22],
  ["designer", 0.18],
  ["product", 0.14],
];

/** What each project spent per day, oldest day first. */
const DAILY_SPEND: Record<string, number[]> = {
  "foreman-app": [0.6, 0.35, 0.8, 0.1, 0.2, 0.75, 0.4],
  "form-trial": [0.3, 0.17, 0.34, 0.06, 0.1, 0.35, 0.2],
  launchpad: [0.2, 0.1, 0.2, 0.04, 0.05, 0.19, 0.12],
};

function sampleCosts(today: string): CostEntry[] {
  return weekEnding(today).flatMap((day, dayIndex) =>
    Object.entries(DAILY_SPEND).flatMap(([projectId, spend]) =>
      PERSONA_SHARE.map(([persona, share]) => ({
        day,
        projectId,
        persona,
        usd: (spend[dayIndex] ?? 0) * share,
      })),
    ),
  );
}

function building(
  work: Pick<Work, "id" | "projectId" | "title" | "team" | "settled">,
  doneTasks: number,
  designOptions?: string[],
): Work {
  return {
    ...work,
    planVersion: 1,
    stage: "building",
    steps: atTask(stepsFor(work), doneTasks),
    need: designOptions ? { kind: "design-pick", options: designOptions } : null,
  };
}

function finished(
  work: Pick<Work, "id" | "projectId" | "title" | "team" | "settled">,
): Work {
  return { ...building(work, Infinity), stage: "done" };
}

function sampleWorks(): Work[] {
  return [
    building(
      {
        id: "how-it-works",
        projectId: "form-trial",
        title: "Add a How it works section",
        team: ["product", "designer"],
        settled: [{ persona: "product", text: "Three short steps under the headline" }],
      },
      7,
      ["One step at a time", "Three in a row"],
    ),
    building(
      {
        id: "dark-theme",
        projectId: "launchpad",
        title: "Dark theme",
        team: ["product", "designer", "developer"],
        settled: [{ persona: "product", text: "Follows the phone setting" }],
      },
      9,
    ),
    building(
      {
        id: "weekly-cost",
        projectId: "foreman-app",
        title: "Weekly cost summary",
        team: ["product", "developer", "quality"],
        settled: [{ persona: "product", text: "One number every Monday" }],
      },
      10,
    ),
    finished({
      id: "thank-you",
      projectId: "form-trial",
      title: "Thank you page",
      team: ["product", "designer", "developer", "quality"],
      settled: [{ persona: "product", text: "Shows after someone sends the form" }],
    }),
    finished({
      id: "running-cost",
      projectId: "foreman-app",
      title: "Running cost in chats",
      team: ["product", "developer", "quality"],
      settled: [{ persona: "product", text: "Shows the cost so far" }],
    }),
  ];
}

const OPENINGS: Record<string, [idea: string, reply: string]> = {
  "how-it-works": [
    "Can we show how the form works on the landing page?",
    "Yes. Three short steps under the headline should do it.",
  ],
  "dark-theme": [
    "New projects should have a dark theme",
    "It will follow the phone setting.",
  ],
  "weekly-cost": ["I want to know what a week costs", "One number every Monday, then."],
  "thank-you": [
    "Say thank you after the form",
    "It shows right after someone sends it.",
  ],
  "running-cost": ["Show what a chat costs", "Small print, always there."],
};

function sampleConversations(works: Work[]): Record<string, Conversation> {
  const thread = ({ id }: Work): Conversation => {
    const [idea, reply] = OPENINGS[id] ?? ["", ""];
    const messages: Message[] = [
      { kind: "didi", id: `${id}-idea`, text: idea },
      { kind: "persona", id: `${id}-reply`, persona: "product", text: reply },
      {
        kind: "persona",
        id: `${id}-card`,
        persona: "foreman",
        card: { kind: "work", workId: id },
      },
    ];
    return { messages, typing: null };
  };
  const main: Message[] = [
    {
      kind: "didi",
      id: "main-idea",
      text: "Can we show how the form works on the landing page?",
    },
    {
      kind: "persona",
      id: "main-planned",
      persona: "foreman",
      text: "The team planned it, and the Designer has two versions for you. Pick one and I will build it.",
      card: { kind: "work", workId: "how-it-works" },
    },
  ];
  return {
    [MAIN_CHAT]: { messages: main, typing: null },
    ...Object.fromEntries(works.map((work) => [work.id, thread(work)])),
  };
}

function sampleLog(now: Date): LogEvent[] {
  const event = (
    minutesAgo: number,
    rest: Pick<LogEvent, "area" | "level" | "text" | "details">,
  ): LogEvent => ({
    id: `sample-${minutesAgo}`,
    at: new Date(now.getTime() - minutesAgo * 60_000).toISOString(),
    ...rest,
  });
  return [
    event(6, {
      area: "github",
      level: "ok",
      text: "pull request checks passed",
      details: { repository: "foreman-app", checks: "6 of 6" },
    }),
    event(19, {
      area: "run",
      level: "error",
      text: "developer run stopped: out of turns",
      details: {
        run: "sample-run-2",
        item: "Dark theme",
        outcome: "budget_exceeded",
        turns: "100 of 100",
        cost: "$0.22",
      },
    }),
    event(20, {
      area: "system",
      level: "ok",
      text: "item returned to building, try 2 of 3",
      details: { item: "Dark theme", move: "in_progress > in_progress" },
    }),
    event(47, {
      area: "system",
      level: "warning",
      text: "model provider busy, waited 60 s",
      details: { run: "sample-run-2", status: "429", retries: "1 of 3" },
    }),
    event(126, {
      area: "github",
      level: "ok",
      text: "deployed to staging",
      details: { repository: "form-trial", seconds: "41" },
    }),
  ];
}

export function createSampleWorkspace(now: Date): Workspace {
  const today = now.toISOString().slice(0, 10);
  const [, , , , dayBefore = today, yesterday = today] = weekEnding(today);
  const works = sampleWorks();
  return {
    readOnly: false,
    today,
    projects: SAMPLE_PROJECTS,
    works,
    conversations: sampleConversations(works),
    settings: {
      paused: false,
      stuckAfterMinutes: 60,
      failedTries: 3,
      dailySpendUsd: 25,
      docsSites: 14,
    },
    pausedProjectIds: [],
    costs: sampleCosts(today),
    reports: [
      {
        day: today,
        movedForward: 2,
        waitingForDidi: 1,
        spentUsd: 1.29,
        scan: "1 finding, already on the list",
      },
      {
        day: yesterday,
        movedForward: 4,
        waitingForDidi: 2,
        spentUsd: 0.35,
        scan: "Nothing new",
      },
      {
        day: dayBefore,
        movedForward: 1,
        waitingForDidi: 1,
        spentUsd: 0.2,
        scan: "2 findings, 1 new idea filed",
      },
    ],
    log: sampleLog(now),
  };
}
