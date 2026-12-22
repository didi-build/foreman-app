// Seam: the rules about work, costs and suggestions (unit): plain values in, plain values out.
import { describe, expect, it } from "vitest";
import { costBy, dayLabel, totalCost, weekEnding } from "../src/workspace/costs.js";
import { createSampleWorkspace } from "../src/workspace/sample/sample-data.js";
import {
  atTask,
  stepsFor,
  teamFor,
  titleFrom,
} from "../src/workspace/sample/script.js";
import { STANDING_QUESTIONS, suggestionsFor } from "../src/workspace/suggestions.js";
import { MAIN_CHAT, type Work, type Workspace } from "../src/workspace/types.js";
import { isPaused, statusOf } from "../src/workspace/work.js";

const workspace = createSampleWorkspace(new Date("2026-06-17T09:41:00Z"));
const [designPick, building] = workspace.works as [Work, Work];

const planning = (need: Work["need"]): Work => ({
  ...building,
  id: "planning",
  stage: need?.kind === "approval" ? "ready" : "planning",
  steps: [],
  need,
});
const withWorks = (...works: Work[]): Workspace => ({ ...workspace, works });

describe("what a piece of work says about itself", () => {
  it("names the step, the task and who is on it", () => {
    expect(statusOf(building, false)).toEqual({
      text: "Make the change",
      persona: "developer",
      active: true,
      phase: "Step 4 of 6",
      progress: 9 / 16,
    });
  });

  it("is not active while it waits for Didi or is paused", () => {
    expect(statusOf(designPick, false)).toMatchObject({
      text: "Two designs, you pick one",
      active: false,
    });
    expect(statusOf(building, true)).toMatchObject({ text: "Paused", active: false });
  });

  it("says who asks and what", () => {
    const work = planning({ kind: "question", persona: "quality", text: "What if?" });
    expect(statusOf(work, false).text).toBe("Quality asks: What if?");
  });

  it("is paused by its own project or by the overall pause", () => {
    const { projectId } = building;
    expect(isPaused(workspace, building)).toBe(false);
    expect(isPaused({ ...workspace, pausedProjectIds: [projectId] }, building)).toBe(
      true,
    );
    const settings = { ...workspace.settings, paused: true };
    expect(isPaused({ ...workspace, settings }, building)).toBe(true);
  });
});

describe("the suggestions", () => {
  const labels = (of: Workspace, id = MAIN_CHAT) =>
    suggestionsFor(of, id).map(({ label }) => label);

  it("puts what moves work soonest first, then the three questions", () => {
    const question = planning({ kind: "question", persona: "product", text: "Which?" });
    const approval = { ...planning({ kind: "approval" }), id: "ready" };
    expect(labels(withWorks(question, approval, designPick)).slice(0, 5)).toEqual([
      "Pick a design",
      "Review the plan",
      ...STANDING_QUESTIONS,
    ]);
  });

  it("always offers the three questions, in every conversation", () => {
    expect(labels(withWorks())).toEqual(expect.arrayContaining(STANDING_QUESTIONS));
    for (const { id } of workspace.works) {
      expect(labels(workspace, id)).toEqual(expect.arrayContaining(STANDING_QUESTIONS));
    }
  });

  it("offers to build the plan version Didi sees", () => {
    const ready = { ...planning({ kind: "approval" }), planVersion: 4 };
    expect(suggestionsFor(withWorks(ready), ready.id)[0]).toMatchObject({
      kind: "build",
      planVersion: 4,
    });
  });
});

describe("the costs", () => {
  it("sum to the same total by day, project and persona", () => {
    const { costs, projects, today } = workspace;
    const total = totalCost(costs);
    const days = costBy(costs, "day", weekEnding(today));
    const each = costBy(
      costs,
      "projectId",
      projects.map(({ id }) => id),
    );
    const personas = costBy(costs, "persona", [
      "product",
      "designer",
      "developer",
      "quality",
    ]);
    for (const parts of [days, each, personas]) {
      expect(parts.reduce((sum, { usd }) => sum + usd, 0)).toBeCloseTo(total);
    }
  });

  it("names today, and other days by weekday", () => {
    expect(weekEnding("2026-03-02")[0]).toBe("2026-02-24");
    expect(dayLabel("2026-06-17", "2026-06-17")).toBe("Today");
    expect(dayLabel("2026-06-15", "2026-06-17")).toBe("Mon");
  });
});

describe("the script", () => {
  it("titles an idea with its first sentence, cut at a word when long", () => {
    expect(titleFrom("add a dark theme. It follows the phone.")).toBe(
      "Add a dark theme",
    );
    const long = titleFrom("word ".repeat(40));
    expect(long.length).toBeLessThanOrEqual(52);
    expect(long.endsWith("word…")).toBe(true);
  });

  it("brings in the personas an idea needs, with Product first", () => {
    expect(teamFor("Fix the delete bug on the settings screen")).toEqual([
      "product",
      "designer",
      "quality",
    ]);
  });

  it("has exactly one active task until everything is done", () => {
    const steps = stepsFor({ team: ["product", "designer"], settled: [] });
    const active = (done: number) =>
      atTask(steps, done)
        .flatMap(({ tasks }) => tasks)
        .filter(({ state }) => state === "active").length;
    expect(active(0)).toBe(1);
    expect(active(5)).toBe(1);
    expect(active(Infinity)).toBe(0);
  });
});
