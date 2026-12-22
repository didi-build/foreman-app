// @vitest-environment jsdom
// Seam: the whole app on the sample client (integration): the routes, the pages and the client
// together, used the way Didi uses them. Only the sample's waiting times and the router differ from
// the app as built.
import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { App } from "../src/app/App.js";
import type { ForemanClient } from "../src/workspace/client.js";
import { createSampleClient } from "../src/workspace/sample/sample-client.js";

beforeEach(() => {
  // jsdom has no layout, so it cannot scroll.
  Element.prototype.scrollIntoView = vi.fn();
  localStorage.clear();
});
afterEach(cleanup);

function openApp(path = "/", client: Partial<ForemanClient> = {}) {
  render(
    <MemoryRouter initialEntries={[path]}>
      <App
        client={{ ...createSampleClient({ typingMs: 0, taskMs: null }), ...client }}
      />
    </MemoryRouter>,
  );
}

const button = (name: RegExp | string) => screen.findByRole("button", { name });
const tap = async (name: RegExp | string) => fireEvent.click(await button(name));

function send(text: string) {
  fireEvent.change(screen.getByLabelText("Message"), { target: { value: text } });
  fireEvent.click(screen.getByRole("button", { name: "Send" }));
}

it("takes an idea from the main chat to a running build", async () => {
  openApp();
  send("Add a search page to form-trial");
  await tap("Open thread: Add a search page to form-trial, needs you");
  await tap("The smallest slice I can try");
  await screen.findByText("joined to look at the screen");
  await tap("On its own screen");
  await screen.findByText("Placement: on its own screen");
  const log = screen.getByRole("log");
  fireEvent.click(await within(log).findByRole("button", { name: "Build it" }));

  const progress = await screen.findByRole("list", { name: "Progress" });
  expect(progress.textContent).toContain("Split into 2 items");
  expect(within(log).queryByRole("button", { name: "Change" })).toBeNull();
});

it("opens a card in place, down to a persona's note", async () => {
  openApp();
  await tap(/^form-trial ?Step 3 of 6/);
  await screen.findByText("Three short steps under the headline");
  await tap("Split into 2 items");
  await screen.findByText(/^Looking for the part/);
  expect(screen.getByRole("heading", { level: 1 }).textContent).toBe("Foreman");
});

it("keeps an unsent message while another thread is open", async () => {
  openApp();
  fireEvent.change(await screen.findByLabelText("Message"), {
    target: { value: "Half a thought" },
  });
  await tap("Open thread: Dark theme");
  expect(screen.getByLabelText<HTMLTextAreaElement>("Message").value).toBe("");
  await tap("Back to the main chat");
  expect(screen.getByLabelText<HTMLTextAreaElement>("Message").value).toBe(
    "Half a thought",
  );
});

it("clears what needs Didi everywhere once the design is picked", async () => {
  openApp("/dashboard");
  await button("Needs me 1 waiting for you");
  await button("form-trial 1 waiting for you");
  await tap("Three in a row");
  await screen.findByText("Nothing needs you");
  await button("Needs me");
  await button("form-trial");
});

it("filters the dashboard by project", async () => {
  openApp("/dashboard");
  await tap("List");
  await screen.findByText("Dark theme");
  await tap("foreman-app");
  expect(screen.queryByText("Dark theme")).toBeNull();
  await screen.findByText("Weekly cost summary");
});

it("reaches every section from the menu", async () => {
  openApp();
  await tap("Menu");
  const menu = screen.getByRole("navigation", { name: "Menu" });
  const labels = within(menu)
    .getAllByRole("button")
    .map(({ textContent }) => textContent);
  expect(labels.slice(0, 4)).toEqual([
    "Chat",
    "Dashboard1 waiting for you",
    "Insights",
    "Settings",
  ]);
  fireEvent.click(within(menu).getByRole("button", { name: "Insights" }));
  await tap(/^Costs/);
  await tap("By persona");
  await screen.findByText("Developer");
});

it("pauses everything, which also holds each project's own switch", async () => {
  openApp("/settings");
  fireEvent.click(await screen.findByRole("switch", { name: "Pause everything" }));
  await tap("launchpad");
  const own = await screen.findByRole<HTMLButtonElement>("switch", {
    name: "Pause this project",
  });
  expect(own.getAttribute("aria-checked")).toBe("true");
  expect(own.disabled).toBe(true);
});

it("shows only the problems in the developer log, and copies one", async () => {
  const writeText = vi.fn().mockResolvedValue(undefined);
  vi.stubGlobal("navigator", { ...navigator, clipboard: { writeText } });
  openApp("/log");
  await tap("Problems");
  expect(screen.queryByText("deployed to staging")).toBeNull();
  await tap(/developer run stopped/);
  await tap("Copy for debugging");
  await button("Copied");
  expect(writeText.mock.calls[0]?.[0]).toContain("outcome: budget_exceeded");
  vi.unstubAllGlobals();
});

it("remembers light or dark on this phone", async () => {
  openApp("/settings");
  fireEvent.change(await screen.findByLabelText("Light or dark"), {
    target: { value: "dark" },
  });
  expect(document.documentElement.dataset.theme).toBe("dark");
  cleanup();
  openApp("/settings");
  expect((await screen.findByLabelText<HTMLSelectElement>("Light or dark")).value).toBe(
    "dark",
  );
});

it("says so when a command does not go through", async () => {
  openApp("/", { pickDesign: () => Promise.reject(new Error("offline")) });
  await tap("Three in a row");
  expect((await screen.findByRole("alert")).textContent).toContain("Try again");
});

it("says so when a thread does not exist", async () => {
  openApp("/thread/gone");
  await screen.findByText("There is nothing here");
  await tap("Open the chat");
  await screen.findByRole("log", { name: "Main chat" });
});
