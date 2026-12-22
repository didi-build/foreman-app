// Foreman on sample data: kept in memory and gone on reload, with scripted personas and builds
// that move by themselves. No model is called and nothing leaves the phone.
import type { ForemanClient } from "../client.js";
import { listNames, PERSONA_NAMES, type Persona } from "../personas.js";
import {
  MAIN_CHAT,
  type Choices,
  type Conversation,
  type LogEvent,
  type Message,
  type Work,
  type Workspace,
} from "../types.js";
import { beingBuilt, isPaused, needingDidi, statusOf } from "../work.js";
import { createSampleWorkspace } from "./sample-data.js";
import {
  atTask,
  DESIGN_STEP,
  JOIN_REASONS,
  listenerFor,
  QUESTIONS,
  standingQuestion,
  stepsFor,
  teamFor,
  titleFrom,
  type Planner,
} from "./script.js";

export type SamplePace = {
  /** How long a persona takes to write a message. */
  typingMs: number;
  /** The time between a build's tasks, or `null` to keep builds still. */
  taskMs: number | null;
};

const PHONE_PACE: SamplePace = { typingMs: 550, taskMs: 2200 };
const COST_PER_TASK_USD = 0.02;
const NEW_THREAD = "Yes, open a thread";
const LEAVE_IT = "No, leave it";

type Spoken = { text?: string; choices?: Omit<Choices, "answered">; workId?: string };

const wait = (ms: number) => new Promise<void>((done) => setTimeout(done, ms));
const isQuestion = (text: string) => /\?$/.test(text);

export function createSampleClient(
  pace: SamplePace = PHONE_PACE,
  now: () => Date = () => new Date(),
): ForemanClient {
  let workspace = createSampleWorkspace(now());
  const followers = new Set<(workspace: Workspace) => void>();
  /** One line of answers per conversation, so a slow thread never holds up another. */
  const queues = new Map<string, Promise<void>>();
  /** Who is still to ask their question, per thread. */
  const stillToAsk = new Map<string, Planner[]>();
  /** An idea that waits for a yes or a project's name, per conversation. */
  const waitingIdeas = new Map<string, string>();
  let ticking: ReturnType<typeof setInterval> | undefined;
  let lastId = 0;
  const newId = () => `m${++lastId}`;

  function update(change: Partial<Workspace>) {
    workspace = { ...workspace, ...change };
    followers.forEach((onUpdate) => onUpdate(workspace));
  }

  function workOf(id: string): Work {
    const work = workspace.works.find((each) => each.id === id);
    if (work === undefined) throw new Error("There is no such work");
    return work;
  }

  function updateWork(id: string, change: Partial<Work>) {
    update({
      works: workspace.works.map((work) =>
        work.id === id ? { ...work, ...change } : work,
      ),
    });
  }

  function conversationOf(id: string): Conversation {
    const conversation = workspace.conversations[id];
    if (conversation === undefined) throw new Error("There is no such chat");
    return conversation;
  }

  function updateConversation(id: string, change: Partial<Conversation>) {
    const next = { ...conversationOf(id), ...change };
    update({ conversations: { ...workspace.conversations, [id]: next } });
  }

  function addMessage(id: string, message: Message) {
    updateConversation(id, {
      typing: null,
      messages: [...conversationOf(id).messages, message],
    });
  }

  async function speak(id: string, persona: Persona, spoken: Spoken) {
    updateConversation(id, { typing: persona });
    await wait(pace.typingMs);
    addMessage(id, {
      kind: "persona",
      id: newId(),
      persona,
      text: spoken.text,
      choices: spoken.choices && { ...spoken.choices, answered: false },
      card: spoken.workId ? { kind: "work", workId: spoken.workId } : undefined,
    });
  }

  function enqueue(id: string, task: () => Promise<void>) {
    const next = (queues.get(id) ?? Promise.resolve()).then(task).catch((error) => {
      console.error("The sample conversation stopped", error);
    });
    queues.set(id, next);
  }

  function closeChoices(id: string) {
    updateConversation(id, {
      messages: conversationOf(id).messages.map((message) =>
        message.kind === "persona" && message.choices
          ? { ...message, choices: { ...message.choices, answered: true } }
          : message,
      ),
    });
  }

  function record(event: Omit<LogEvent, "id" | "at">) {
    const entry = { ...event, id: newId(), at: now().toISOString() };
    update({ log: [entry, ...workspace.log].slice(0, 60) });
  }

  // Planning, in a thread

  async function joinThread(workId: string, persona: Planner) {
    const { team } = workOf(workId);
    if (team.includes(persona)) return;
    updateWork(workId, { team: [...team, persona] });
    const reason = JOIN_REASONS[persona];
    addMessage(workId, { kind: "joined", id: newId(), persona, reason });
  }

  async function askNext(workId: string) {
    const [persona] = stillToAsk.get(workId) ?? [];
    if (persona === undefined) {
      updateWork(workId, { stage: "ready", need: { kind: "approval" } });
      return speak(workId, "foreman", {
        text: "I think we have it. Here is what we settled on.",
        workId,
      });
    }
    await joinThread(workId, persona);
    const { text, options, sketched } = QUESTIONS[persona];
    await speak(workId, persona, {
      text,
      choices: { options, sketched, recommended: 0 },
    });
    updateWork(workId, { need: { kind: "question", persona, text } });
  }

  async function takeAnswer(workId: string, persona: Planner, answer: string) {
    closeChoices(workId);
    settle(workId, persona, QUESTIONS[persona].settles(answer));
    updateWork(workId, { need: null });
    stillToAsk.set(workId, (stillToAsk.get(workId) ?? []).slice(1));
    await askNext(workId);
  }

  function settle(workId: string, persona: Persona, text: string) {
    const { settled, planVersion } = workOf(workId);
    updateWork(workId, {
      settled: [...settled, { persona, text }],
      planVersion: planVersion + 1,
    });
  }

  async function openThread(idea: string, projectId: string) {
    const id = `work-${newId()}`;
    const team = teamFor(idea);
    const work: Work = {
      id,
      projectId,
      title: titleFrom(idea),
      stage: "planning",
      planVersion: 1,
      team: [],
      settled: [],
      steps: [],
      need: null,
    };
    stillToAsk.set(id, team);
    update({
      works: [work, ...workspace.works],
      conversations: {
        ...workspace.conversations,
        [id]: {
          messages: [{ kind: "didi", id: newId(), text: idea }],
          typing: null,
        },
      },
    });
    enqueue(id, () => askNext(id));
    await speak(MAIN_CHAT, "foreman", {
      text: `I opened a thread for that under ${projectId}. ${listNames(team)} will plan it with you there. Keep going here if something else is on your mind.`,
      workId: id,
    });
  }

  // Answers

  /** Answers a question about everything, and says whether it was one. */
  async function answerStanding(id: string, text: string): Promise<boolean> {
    const question = standingQuestion(text);
    if (question === null) return false;
    if (question === "cost") {
      await speak(id, "foreman", { text: "Here is what each project used." });
      addMessage(id, {
        kind: "persona",
        id: newId(),
        persona: "foreman",
        card: { kind: "cost" },
      });
      return true;
    }
    const asksForNeeds = question === "needs-me";
    const works = asksForNeeds ? needingDidi(workspace) : beingBuilt(workspace);
    const count = works.length;
    const summary = asksForNeeds
      ? [
          "Nothing needs you right now.",
          "One thing needs you.",
          `${count} things need you.`,
        ]
      : [
          "Nothing is building right now.",
          "One build is moving along.",
          `${count} builds are moving along.`,
        ];
    await speak(id, "foreman", { text: summary[Math.min(count, 2)] });
    for (const { id: workId } of works) {
      addMessage(id, {
        kind: "persona",
        id: newId(),
        persona: "foreman",
        card: { kind: "work", workId },
      });
    }
    return true;
  }

  async function hearInMainChat(text: string) {
    if (await answerStanding(MAIN_CHAT, text)) return;
    const named = workspace.projects.find(({ name }) =>
      text.toLowerCase().includes(name.toLowerCase()),
    );
    const waitingIdea = waitingIdeas.get(MAIN_CHAT);
    closeChoices(MAIN_CHAT);
    waitingIdeas.delete(MAIN_CHAT);
    if (named) return openThread(waitingIdea ?? text, named.id);
    if (/^(hi|hey|hello|thanks|thank you)\b/i.test(text) && text.length < 20) {
      return speak(MAIN_CHAT, "foreman", {
        text: "Hi. Tell me what you want to build, or ask how things are going.",
      });
    }
    waitingIdeas.set(MAIN_CHAT, text);
    return speak(MAIN_CHAT, "foreman", {
      text: "I like it. Which project is it for?",
      choices: { options: workspace.projects.map(({ name }) => name) },
    });
  }

  async function hearAfterPlanning(work: Work, text: string) {
    const idea = waitingIdeas.get(work.id);
    if (idea !== undefined && (text === NEW_THREAD || text === LEAVE_IT)) {
      closeChoices(work.id);
      waitingIdeas.delete(work.id);
      if (text === LEAVE_IT) {
        return speak(work.id, "foreman", { text: "All right, I left it." });
      }
      enqueue(MAIN_CHAT, () => openThread(idea, work.projectId));
      return speak(work.id, "foreman", {
        text: "Opened. You will find it in the main chat.",
      });
    }
    if (isQuestion(text)) {
      if (work.need?.kind === "design-pick") {
        return speak(work.id, "designer", {
          text: `I would go with "${work.need.options[0]}". It is easier to read on a small phone. It is your call, though.`,
        });
      }
      const status = statusOf(work, isPaused(workspace, work));
      return speak(work.id, status.persona, {
        text: `${status.phase}. Right now: ${status.text}.`,
      });
    }
    waitingIdeas.set(work.id, text);
    const reason =
      work.stage === "done"
        ? "This one is finished."
        : "This build has started, so I will not change it halfway.";
    return speak(work.id, "foreman", {
      text: `${reason} Shall I open a new thread for that?`,
      choices: { options: [NEW_THREAD, LEAVE_IT], recommended: 0 },
    });
  }

  async function hearInThread(workId: string, text: string) {
    if (await answerStanding(workId, text)) return;
    const work = workOf(workId);
    if (work.stage === "building" || work.stage === "done") {
      return hearAfterPlanning(work, text);
    }
    const [asking] = stillToAsk.get(workId) ?? [];
    if (asking !== undefined) {
      if (!isQuestion(text)) return takeAnswer(workId, asking, text);
      const { options, reason } = QUESTIONS[asking];
      return speak(workId, asking, {
        text: `I would go with "${options[0]}". ${reason}`,
      });
    }
    const listener = listenerFor(text);
    await joinThread(workId, listener);
    settle(workId, listener, text);
    return speak(workId, listener, {
      text: "Makes sense. I added that to the plan.",
      workId,
    });
  }

  // Builds

  function advance(work: Work) {
    const tasks = work.steps.flatMap(({ tasks: each }) => each);
    const finishedTask = tasks.find(({ state }) => state === "active");
    const doneTasks = tasks.filter(({ state }) => state === "done").length + 1;
    const steps = atTask(work.steps, doneTasks);
    const step = work.steps.find(({ tasks: each }) =>
      each.some(({ state }) => state === "active"),
    );
    if (finishedTask === undefined || step === undefined) return;

    record({
      area: "system",
      level: "ok",
      text: `${finishedTask.text}: done`,
      details: { item: work.title, step: step.title, by: PERSONA_NAMES[step.persona] },
    });
    const { today, costs } = workspace;
    const { projectId } = work;
    const entry = {
      day: today,
      projectId,
      persona: step.persona,
      usd: COST_PER_TASK_USD,
    };
    update({ costs: [...costs, entry] });

    if (doneTasks === tasks.length) {
      updateWork(work.id, { steps, stage: "done" });
      enqueue(MAIN_CHAT, () =>
        speak(MAIN_CHAT, "foreman", {
          text: `"${work.title}" is done and on staging.`,
          workId: work.id,
        }),
      );
      return;
    }
    const design = steps[DESIGN_STEP];
    const waitsForPick =
      design?.persona === "designer" && design.tasks.at(-1)?.state === "active";
    if (!waitsForPick) return updateWork(work.id, { steps });
    updateWork(work.id, {
      steps,
      need: {
        kind: "design-pick",
        options: ["Keep it on this screen", "Give it more room"],
      },
    });
    enqueue(work.id, () =>
      speak(work.id, "designer", {
        text: "Two versions are ready. Which one should we build?",
        workId: work.id,
      }),
    );
  }

  function tick() {
    beingBuilt(workspace)
      .filter((work) => !isPaused(workspace, work))
      .forEach(advance);
  }

  return {
    follow(onUpdate) {
      followers.add(onUpdate);
      onUpdate(workspace);
      if (pace.taskMs !== null) ticking ??= setInterval(tick, pace.taskMs);
      return () => {
        followers.delete(onUpdate);
        if (followers.size > 0) return;
        clearInterval(ticking);
        ticking = undefined;
      };
    },

    async sendMessage(conversationId, text) {
      addMessageKeepingTyping(conversationId, text);
      enqueue(conversationId, () =>
        conversationId === MAIN_CHAT
          ? hearInMainChat(text)
          : hearInThread(conversationId, text),
      );
    },

    async buildPlan(workId, planVersion) {
      const work = workOf(workId);
      if (work.stage !== "ready") throw new Error("The plan is not ready to build");
      if (work.planVersion !== planVersion) throw new Error("The plan has changed");
      const planned = stepsFor(work);
      const settledTasks = planned[0]?.tasks.length ?? 0;
      updateWork(workId, {
        stage: "building",
        need: null,
        steps: atTask(planned, settledTasks),
      });
      enqueue(workId, () =>
        speak(workId, "foreman", {
          text: "On it. The card stays up to date, so you can leave this and come back.",
        }),
      );
    },

    async pickDesign(workId, option) {
      const work = workOf(workId);
      if (work.need?.kind !== "design-pick" || !work.need.options.includes(option)) {
        throw new Error("There is no such design to pick");
      }
      updateWork(workId, {
        need: null,
        settled: [...work.settled, { persona: "designer", text: `Design: ${option}` }],
      });
      advance(workOf(workId));
      enqueue(workId, () =>
        speak(workId, "designer", {
          text: `"${option}" it is. Handing it to the Developer.`,
        }),
      );
    },

    async changeSettings(change) {
      update({ settings: { ...workspace.settings, ...change } });
    },

    async pauseProject(projectId, paused) {
      const others = workspace.pausedProjectIds.filter((id) => id !== projectId);
      update({ pausedProjectIds: paused ? [...others, projectId] : others });
    },

    async forgetMemory(projectId) {
      update({
        projects: workspace.projects.map((project) =>
          project.id === projectId ? { ...project, memory: null } : project,
        ),
      });
    },
  };

  /** Didi's own message shows at once, even while a persona is writing. */
  function addMessageKeepingTyping(id: string, text: string) {
    const { messages } = conversationOf(id);
    updateConversation(id, {
      messages: [...messages, { kind: "didi", id: newId(), text }],
    });
  }
}
