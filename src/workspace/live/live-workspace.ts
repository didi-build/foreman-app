// What Foreman's service sends (Foreman's ADR 0126, src/core/app-workspace.ts there) and how it
// becomes the app's own workspace. The conversations are made here: Foreman stores none yet, so
// each thread is its work's card, and the main chat says what needs Didi and answers the three
// questions that are always there.
import type { Persona } from "../personas.js";
import { standingReply, type StandingReply } from "../standing-answers.js";
import {
  MAIN_CHAT,
  type Conversation,
  type Message,
  type OverallSettings,
  type Project,
  type Request,
  type Step,
  type Work,
  type Workspace,
} from "../types.js";

export type ServiceWorkspace = {
  today: string;
  projects: Pick<
    Project,
    "id" | "name" | "hosting" | "hasFileStorage" | "packageRegistries"
  >[];
  works: (Pick<Work, "id" | "projectId" | "title" | "stage"> & {
    working: boolean;
    team: Persona[];
    steps: Step[];
    needs: Request[];
  })[];
  settings: OverallSettings;
  /** Windmill's Answer a request form. */
  answerPage: string;
};

/** A question asked since the app opened. It is not stored, so it goes when the app closes. */
export type Asked = { conversationId: string; text: string; reply: StandingReply };

function saidByForeman(id: string, { text, cards }: StandingReply): Message[] {
  return [
    { kind: "persona", id, persona: "foreman", text },
    ...cards.map((card, index): Message => ({
      kind: "persona",
      id: `${id}-${index}`,
      persona: "foreman",
      card,
    })),
  ];
}

const quiet = (messages: Message[]): Conversation => ({ messages, typing: null });

export function liveWorkspace(sent: ServiceWorkspace, asked: Asked[]): Workspace {
  const works = sent.works.map(({ needs, team, ...work }): Work => ({
    ...work,
    team: team.length > 0 ? team : ["foreman"],
    planVersion: 0,
    settled: [],
    need:
      needs.length > 0
        ? { kind: "requests", requests: needs, answerPage: sent.answerPage }
        : null,
  }));
  const workspace: Workspace = {
    readOnly: true,
    today: sent.today,
    projects: sent.projects.map((project) => ({
      ...project,
      holdsPersonalData: null,
      memory: null,
    })),
    works,
    conversations: {},
    settings: sent.settings,
    pausedProjectIds: [],
    costs: [],
    reports: [],
    log: [],
  };
  const answersIn = (conversationId: string) =>
    asked.flatMap((each, index): Message[] =>
      each.conversationId === conversationId
        ? [
            { kind: "didi", id: `asked-${index}`, text: each.text },
            ...saidByForeman(`answer-${index}`, each.reply),
          ]
        : [],
    );
  const opening = standingReply(workspace, "What needs me?");
  const conversations: Workspace["conversations"] = {
    [MAIN_CHAT]: quiet([
      ...(opening ? saidByForeman("opening", opening) : []),
      ...answersIn(MAIN_CHAT),
    ]),
  };
  for (const { id } of works) {
    conversations[id] = quiet([
      {
        kind: "persona",
        id: `card-${id}`,
        persona: "foreman",
        card: { kind: "work", workId: id },
      },
      ...answersIn(id),
    ]);
  }
  return { ...workspace, conversations };
}
