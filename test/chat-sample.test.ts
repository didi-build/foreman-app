// Seam: the sample chat without a browser (unit): the plan's editing rules, the scripted Council,
// and what the sample client refuses.
import { describe, expect, it } from "vitest";
import { editByCouncil, editByDidi, EMPTY_PLAN } from "../src/chat/plan.js";
import { createSampleChatClient } from "../src/chat/sample/sample-client.js";
import { nextTurn, titleFrom } from "../src/chat/sample/script.js";

describe("the plan's editing rules", () => {
  it("keeps a part Didi wrote by hand when the Council edits it", () => {
    const byDidi = editByDidi(EMPTY_PLAN, { part: "title", value: "Mine" });
    const after = editByCouncil(byDidi, { part: "title", value: "The Council's" });
    expect(after.title).toBe("Mine");
  });

  it("lets Didi edit the same part again", () => {
    const once = editByDidi(EMPTY_PLAN, { part: "title", value: "First" });
    const twice = editByDidi(once, { part: "title", value: "Second" });
    expect(twice.title).toBe("Second");
    expect(twice.editedByHand).toEqual(["title"]);
  });
});

describe("the scripted Council", () => {
  it("titles the plan with the idea's first sentence, cut at a word when long", () => {
    expect(titleFrom("Add a dark theme. It should follow the phone.")).toBe(
      "Add a dark theme",
    );
    const long = titleFrom("word ".repeat(40));
    expect(long.length).toBeLessThanOrEqual(61);
    expect(long.endsWith("word…")).toBe(true);
  });

  it("says so when a late note would change a plan written by hand", () => {
    const plan = editByDidi(EMPTY_PLAN, { part: "plan", value: "Mine" });
    const turn = nextTurn(plan, 5, "One more thing");
    expect(turn.plan.plan).toBe("Mine");
    expect(turn.entries).toMatchObject([
      { kind: "council", text: expect.stringContaining("by hand") },
    ]);
  });
});

describe("the sample client", () => {
  it("refuses to submit a plan that is not ready", async () => {
    const client = createSampleChatClient({ councilMs: 0, milestoneMs: 0 });
    const chatId = await client.startChat("foreman-app");
    await expect(client.submitPlan(chatId)).rejects.toThrow(/not ready/);
  });

  it("tells a follower when there is no such chat", () => {
    const client = createSampleChatClient();
    const updates: unknown[] = [];
    client.follow("gone", (chat) => updates.push(chat));
    expect(updates).toEqual([null]);
  });
});
