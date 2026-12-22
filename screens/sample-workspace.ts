// The sample workspace every screen entry shows, at the moment the screenshots freeze the clock.
import type { ChatPageProps } from "../src/ui/ChatPage.js";
import type { WorkActions } from "../src/ui/WorkCardFor.js";
import { createSampleWorkspace } from "../src/workspace/sample/sample-data.js";
import { MAIN_CHAT, type Work, type Workspace } from "../src/workspace/types.js";

export const ignore = () => {};

export const NO_ACTIONS: WorkActions = {
  onBuild: ignore,
  onChangePlan: ignore,
  onPickDesign: ignore,
  onOpenThread: ignore,
};

export const SAMPLE_WORKSPACE = createSampleWorkspace(new Date("2026-06-17T09:41:00Z"));

/** The props of a chat screen in which nothing happens. */
export function chatProps(
  conversationId: string = MAIN_CHAT,
  workspace: Workspace = SAMPLE_WORKSPACE,
): ChatPageProps {
  return {
    workspace,
    conversationId,
    draft: "",
    actions: NO_ACTIONS,
    onDraftChange: ignore,
    onSend: ignore,
    onOpenMenu: ignore,
    onOpenMainChat: ignore,
  };
}

const PLANNED: Work = {
  id: "edit-answers",
  projectId: "form-trial",
  title: "Let people edit a form answer after sending it",
  stage: "planning",
  planVersion: 2,
  team: ["product", "quality"],
  settled: [
    { persona: "product", text: "First version: the smallest slice I can try" },
  ],
  steps: [],
  need: {
    kind: "question",
    persona: "quality",
    text: "What would bother you most if it broke?",
  },
};

/** The sample with one more idea in planning, whose thread has two personas in it. */
export const PLANNING_WORKSPACE: Workspace = {
  ...SAMPLE_WORKSPACE,
  works: [PLANNED, ...SAMPLE_WORKSPACE.works],
  conversations: {
    ...SAMPLE_WORKSPACE.conversations,
    [PLANNED.id]: {
      typing: null,
      messages: [
        { kind: "didi", id: "1", text: PLANNED.title },
        {
          kind: "joined",
          id: "2",
          persona: "product",
          reason: "joined to shape the idea",
        },
        {
          kind: "persona",
          id: "3",
          persona: "product",
          text: "How big should the first version be?",
        },
        { kind: "didi", id: "4", text: "The smallest slice I can try" },
        {
          kind: "joined",
          id: "5",
          persona: "quality",
          reason: "joined to check what could go wrong",
        },
        {
          kind: "persona",
          id: "6",
          persona: "quality",
          text: "What would bother you most if it broke?",
          choices: {
            options: ["Losing what someone typed", "Showing something out of date"],
            recommended: 0,
            answered: false,
          },
        },
      ],
    },
  },
};

const READY: Work = {
  ...PLANNED,
  stage: "ready",
  planVersion: 3,
  settled: [
    ...PLANNED.settled,
    { persona: "quality", text: "Tests hardest for: losing what someone typed" },
  ],
  need: { kind: "approval" },
};

/** The same idea once its plan is settled. */
export const READY_WORKSPACE: Workspace = {
  ...PLANNING_WORKSPACE,
  works: [READY, ...SAMPLE_WORKSPACE.works],
  conversations: {
    ...SAMPLE_WORKSPACE.conversations,
    [READY.id]: {
      typing: null,
      messages: [
        { kind: "didi", id: "7", text: "Losing what someone typed" },
        {
          kind: "persona",
          id: "8",
          persona: "foreman",
          text: "I think we have it. Here is what we settled on.",
          card: { kind: "work", workId: READY.id },
        },
      ],
    },
  },
};
