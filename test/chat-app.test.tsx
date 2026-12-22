// @vitest-environment jsdom
// Seam: the whole app on the sample client (integration): the pages, the screens and the client
// together, used the way Didi uses them. Only the sample's waiting times and the router differ from
// the app as built.
import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { App } from "../src/app/App.js";
import type { ChatClient } from "../src/chat/client.js";
import { createSampleChatClient } from "../src/chat/sample/sample-client.js";

beforeEach(() => {
  // jsdom has no layout, so it has no scrolling either.
  vi.stubGlobal("scrollTo", vi.fn());
});
afterEach(cleanup);

function openApp(
  client: ChatClient = createSampleChatClient({ councilMs: 0, milestoneMs: 0 }),
  path = "/",
) {
  render(
    <MemoryRouter initialEntries={[path]}>
      <App client={client} />
    </MemoryRouter>,
  );
}

const tap = async (name: RegExp) =>
  fireEvent.click(await screen.findByRole("button", { name }));

function send(text: string) {
  fireEvent.change(screen.getByLabelText("Message to the Council"), {
    target: { value: text },
  });
  fireEvent.click(screen.getByRole("button", { name: "Send" }));
}

async function shapePlan() {
  await tap(/^foreman-app/);
  await screen.findByText("What do you want to build?");
  send("Show what a plan costs");
  await tap(/My own day/);
  await tap(/smallest slice/);
  await tap(/^Recommended No,/);
  await screen.findByRole("button", { name: "Submit plan" });
}

it("shapes a plan by tapping, submits it and follows it to Done", async () => {
  openApp();
  await shapePlan();
  const card = screen.getByRole("button", { name: /^Show what a plan costs/ });
  expect(card.textContent).toContain("My own day with Foreman");
  expect(card.textContent).toContain("Needs Didi No");

  await tap(/^Submit plan$/);
  const progress = await screen.findByRole("list", { name: "Progress" });
  await within(progress).findByText("Done");
  expect(screen.queryByLabelText("Message to the Council")).toBeNull();
});

it("takes an answer in Didi's own words", async () => {
  openApp();
  await tap(/^form-trial/);
  await screen.findByText("What do you want to build?");
  send("Add a thank you page");
  await tap(/Answer in my own words/);
  expect(document.activeElement).toBe(screen.getByLabelText("Message to the Council"));
  send("People should know their form arrived");
  await screen.findByText("How big should the first version be?");
  expect(
    screen.getByRole("button", { name: /^Add a thank you page/ }).textContent,
  ).toContain("People should know their form arrived");
});

it("keeps a part edited by hand when the Council adds to the plan", async () => {
  openApp();
  await shapePlan();
  await tap(/^Show what a plan costs/);
  await tap(/^Edit Plan$/);
  fireEvent.change(screen.getByRole("textbox", { name: "Plan" }), {
    target: { value: "One number above the submit button." },
  });
  await tap(/^Save$/);
  await screen.findByText(/You wrote this part/);
  await tap(/^Close$/);
  send("Also show it per item");
  await screen.findByText(/left it as it is/);
  expect(
    screen.getByRole("button", { name: /^Show what a plan costs/ }).textContent,
  ).toContain("One number above the submit button.");
});

it("shows a submitted plan as read only, with what needs Didi", async () => {
  openApp();
  await tap(/How it works.*needs you/);
  await screen.findByText("Pick one of two designs");
  await tap(/^Add a How it works section/);
  await screen.findByRole("heading", { name: "Direction" });
  expect(screen.queryByRole("button", { name: /^Edit/ })).toBeNull();
});

it("says so when an action does not go through", async () => {
  const client = createSampleChatClient({ councilMs: 0, milestoneMs: 0 });
  openApp({ ...client, submitPlan: () => Promise.reject(new Error("offline")) });
  await shapePlan();
  await tap(/^Submit plan$/);
  expect((await screen.findByRole("alert")).textContent).toMatch(/did not go through/);
  expect(screen.getByRole("button", { name: "Submit plan" })).toBeDefined();
});

it("offers a way back from a chat that is not there", async () => {
  openApp(undefined, "/chat/gone");
  await screen.findByText("This chat is not here any more.");
  await tap(/Back to your chats/);
  await screen.findByRole("heading", { name: "Chat" });
});
