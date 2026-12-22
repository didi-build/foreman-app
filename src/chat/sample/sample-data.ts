// Sample content in Foreman's own kind of work (design/BRIEF.md section 7).
import type { Conversation, Project } from "../types.js";

export const SAMPLE_PROJECTS: Project[] = [
  { slug: "foreman-app", purpose: "Foreman's own app" },
  { slug: "form-trial", purpose: "A small project for trying forms" },
  { slug: "launchpad", purpose: "The template new projects start from" },
];

/** What happens to a submitted plan, in order. */
export const SAMPLE_MILESTONES: string[] = [
  "Plan submitted",
  "Accepted by the Council",
  "Split into 2 items by Triage",
  "Item 1 of 2 merged",
  "Item 2 of 2 merged",
  "On staging",
  "Done",
];

/** A plan submitted earlier that now waits for Didi. */
export const SAMPLE_SUBMITTED_CHAT: Conversation = {
  id: "sample-how-it-works",
  projectSlug: "form-trial",
  stage: "submitted",
  councilIsWorking: false,
  entries: [
    {
      kind: "didi",
      id: "how-1",
      text: "Add a How it works section to the landing page.",
    },
    {
      kind: "council",
      id: "how-2",
      text: "That is all I need. Check the plan card, change anything that is off, then submit it.",
      lookedAt: ["the product direction", "index.html"],
    },
  ],
  plan: {
    title: "Add a How it works section",
    plan: "Three short steps under the headline: write the form, share the link, read the answers.",
    direction: "A visitor understands form-trial in ten seconds.",
    needsDidi: true,
    editedByHand: ["direction"],
  },
  milestones: [
    { id: "how-m1", text: "Plan submitted", state: "done" },
    { id: "how-m2", text: "Accepted by the Council", state: "done" },
    { id: "how-m3", text: "Split into 2 items by Triage", state: "done" },
    { id: "how-m4", text: "Pick one of two designs", state: "needs-didi" },
  ],
  costUsd: 0.42,
};
