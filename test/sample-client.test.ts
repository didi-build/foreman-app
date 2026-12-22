// Seam: the sample client behind the `ForemanClient` interface (unit), without a browser: what
// Foreman's real service must also do, such as threads that never wait for each other and an
// approval that names one plan version.
import { describe, expect, it, vi } from "vitest";
import {
  createSampleClient,
  type SamplePace,
} from "../src/workspace/sample/sample-client.js";
import { MAIN_CHAT, type Work, type Workspace } from "../src/workspace/types.js";

function start(pace: SamplePace = { typingMs: 0, taskMs: null }) {
  const client = createSampleClient(pace);
  let latest: Workspace | undefined;
  const stop = client.follow((workspace) => {
    latest = workspace;
  });
  const now = () => {
    if (latest === undefined) throw new Error("follow answered nothing");
    return latest;
  };
  const workTitled = (title: string): Work => {
    const work = now().works.find((each) => each.title === title);
    if (work === undefined) throw new Error(`No work is titled ${title}`);
    return work;
  };
  return { client, stop, now, workTitled };
}

type Started = ReturnType<typeof start>;

async function planToReady({ client, workTitled }: Started, idea: string) {
  await client.sendMessage(MAIN_CHAT, `${idea} in form-trial`);
  const title = `${idea} in form-trial`;
  await vi.waitFor(() => expect(workTitled(title).need?.kind).toBe("question"));
  while (workTitled(title).stage === "planning") {
    const { id, settled } = workTitled(title);
    await client.sendMessage(id, "The small one");
    await vi.waitFor(() => {
      const work = workTitled(title);
      expect(work.settled.length).toBeGreaterThan(settled.length);
      expect(work.need).not.toBeNull();
    });
  }
  return workTitled(title);
}

describe("the sample client", () => {
  it("shows Didi's message at once, before any answer", async () => {
    const { client, now } = start({ typingMs: 60_000, taskMs: null });
    await client.sendMessage(MAIN_CHAT, "Hello");
    expect(now().conversations[MAIN_CHAT]?.messages.at(-1)).toMatchObject({
      kind: "didi",
      text: "Hello",
    });
  });

  it("plans two ideas side by side, each in its own thread", async () => {
    const started = start();
    await started.client.sendMessage(MAIN_CHAT, "Add a search page to form-trial");
    await started.client.sendMessage(MAIN_CHAT, "Send a weekly email from foreman-app");
    await vi.waitFor(() => {
      const planning = started.now().works.filter(({ stage }) => stage === "planning");
      expect(planning.map(({ need }) => need?.kind)).toEqual(["question", "question"]);
    });
  });

  it("asks which project an idea is for when it cannot tell", async () => {
    const { client, now } = start();
    await client.sendMessage(MAIN_CHAT, "Add a search box");
    await vi.waitFor(() =>
      expect(now().conversations[MAIN_CHAT]?.messages.at(-1)).toMatchObject({
        choices: { options: ["foreman-app", "form-trial", "launchpad"] },
      }),
    );
    await client.sendMessage(MAIN_CHAT, "launchpad");
    await vi.waitFor(() =>
      expect(now().works[0]).toMatchObject({
        title: "Add a search box",
        projectId: "launchpad",
      }),
    );
  });

  it("refuses to build a plan that changed after Didi saw it", async () => {
    const started = start();
    const { client, workTitled } = started;
    const ready = await planToReady(started, "Add a search page");
    await client.sendMessage(ready.id, "Also search old answers");
    await vi.waitFor(() =>
      expect(workTitled(ready.title).planVersion).toBeGreaterThan(ready.planVersion),
    );
    await expect(client.buildPlan(ready.id, ready.planVersion)).rejects.toThrow(
      /changed/,
    );
    await client.buildPlan(ready.id, workTitled(ready.title).planVersion);
    expect(workTitled(ready.title).stage).toBe("building");
  });

  it("starts a build once, however often it is tapped", async () => {
    const started = start();
    const ready = await planToReady(started, "Add a search page");
    await started.client.buildPlan(ready.id, ready.planVersion);
    await expect(started.client.buildPlan(ready.id, ready.planVersion)).rejects.toThrow(
      /not ready/,
    );
  });

  it("holds a build at the design pick, then takes it to Done", async () => {
    const started = start({ typingMs: 0, taskMs: 1 });
    const { client, workTitled, now, stop } = started;
    const ready = await planToReady(started, "Add a search page");
    const spent = now().costs.length;
    await client.buildPlan(ready.id, ready.planVersion);
    await vi.waitFor(() =>
      expect(workTitled(ready.title).need?.kind).toBe("design-pick"),
    );
    await client.pickDesign(ready.id, "Give it more room");
    await vi.waitFor(() => expect(workTitled(ready.title).stage).toBe("done"));
    expect(now().costs.length).toBeGreaterThan(spent);
    stop();
  });

  it("moves nothing in a paused project while the others go on", async () => {
    const { client, workTitled, stop } = start({ typingMs: 0, taskMs: 1 });
    const before = workTitled("Dark theme");
    await client.pauseProject("launchpad", true);
    const paused = workTitled("Dark theme").steps;
    await vi.waitFor(() =>
      expect(workTitled("Weekly cost summary").stage).toBe("done"),
    );
    expect(before.projectId).toBe("launchpad");
    expect(workTitled("Dark theme").steps).toEqual(paused);
    stop();
  });

  it("does not change a build that has started, and offers a new thread instead", async () => {
    const { client, now, workTitled } = start();
    const { id, settled } = workTitled("Weekly cost summary");
    await client.sendMessage(id, "Add a chart to it");
    await vi.waitFor(() =>
      expect(now().conversations[id]?.messages.at(-1)).toMatchObject({
        choices: { options: ["Yes, open a thread", "No, leave it"] },
      }),
    );
    expect(workTitled("Weekly cost summary").settled).toEqual(settled);
    await client.sendMessage(id, "Yes, open a thread");
    await vi.waitFor(() =>
      expect(workTitled("Add a chart to it").projectId).toBe("foreman-app"),
    );
  });
});
