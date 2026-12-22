// Real work as Foreman's service sends it, with made-up content, for the screens that show it.
import {
  liveWorkspace,
  type ServiceWorkspace,
} from "../src/workspace/live/live-workspace.js";

export const SENT: ServiceWorkspace = {
  today: "2026-06-17",
  projects: [
    {
      id: "p1",
      name: "launchpad",
      hosting: "Cloudflare",
      hasFileStorage: false,
      packageRegistries: ["registry.npmjs.org"],
    },
    {
      id: "p2",
      name: "form-trial",
      hosting: "Cloudflare",
      hasFileStorage: true,
      packageRegistries: [],
    },
  ],
  works: [
    {
      id: "w1",
      projectId: "p1",
      title: "Weekly summary of the checks",
      stage: "building",
      working: false,
      team: ["product", "designer"],
      steps: [
        {
          title: "Design the summary",
          persona: "designer",
          tasks: [
            { text: "Explore designs", state: "done" },
            { text: "You pick one", state: "active" },
            { text: "Finish the design", state: "todo" },
            { text: "Review it", state: "todo" },
            { text: "Check it on staging", state: "todo" },
          ],
        },
        {
          title: "Build the summary",
          persona: "developer",
          tasks: [
            { text: "Build it", state: "todo" },
            { text: "Review it", state: "todo" },
            { text: "Check it on staging", state: "todo" },
          ],
        },
      ],
      needs: [
        { id: "r1", persona: "designer", text: "Pick a design" },
        {
          id: "r2",
          persona: "product",
          text: "The team may need one more documentation site. May it read docs.example.com?",
        },
      ],
    },
    {
      id: "w2",
      projectId: "p2",
      title: "Send a copy of each answer",
      stage: "building",
      working: true,
      team: ["product", "developer"],
      steps: [
        {
          title: "Add the copy",
          persona: "developer",
          tasks: [
            { text: "Build it", state: "active" },
            { text: "Review it", state: "todo" },
            { text: "Check it on staging", state: "todo" },
          ],
        },
      ],
      needs: [],
    },
    {
      id: "w3",
      projectId: "p2",
      title: "A page that explains the form",
      stage: "planning",
      working: false,
      team: [],
      steps: [],
      needs: [],
    },
  ],
  settings: {
    paused: false,
    stuckAfterMinutes: 45,
    failedTries: 3,
    dailySpendUsd: null,
    docsSites: 14,
  },
  answerPage: "https://windmill.example.com/answer",
};

export const LIVE_WORKSPACE = liveWorkspace(SENT, []);
