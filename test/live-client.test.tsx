// @vitest-environment jsdom
// Seam: the whole app on the live client (integration), with a stand-in for Foreman's service at
// `fetch`. Covered: signing in and out, real work in the chat and the dashboard, what is off until
// later slices, the asking every few seconds, and a service that does not answer.
import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
  within,
} from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { SENT } from "../screens/live-workspace.js";
import { App } from "../src/app/App.js";
import {
  ASK_EVERY_MS,
  createLiveClient,
  SIGN_IN_URL,
} from "../src/workspace/live/live-client.js";
import type { ServiceWorkspace } from "../src/workspace/live/live-workspace.js";

let answer: () => Response;
let requests: { path: string; init?: RequestInit }[];
let hidden: boolean;

const sends =
  (workspace: ServiceWorkspace, tag = '"one"') =>
  () =>
    Response.json(workspace, { headers: { etag: tag } });
const refuses = () => Response.json({ error: "not signed in" }, { status: 401 });

beforeEach(() => {
  vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
  Element.prototype.scrollIntoView = vi.fn();
  localStorage.clear();
  answer = sends(SENT);
  requests = [];
  hidden = false;
  vi.spyOn(document, "hidden", "get").mockImplementation(() => hidden);
  vi.stubGlobal("fetch", async (path: string, init?: RequestInit) => {
    requests.push({ path, init });
    return answer();
  });
});
afterEach(() => {
  cleanup();
  vi.useRealTimers();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

/** Lets answers arrive, and then `ms` of waiting pass. */
const pass = (ms = 0) => act(() => vi.advanceTimersByTimeAsync(ms));

async function openApp(path = "/") {
  render(
    <MemoryRouter initialEntries={[path]}>
      <App client={createLiveClient()} signInUrl={SIGN_IN_URL} />
    </MemoryRouter>,
  );
  await pass();
}
const tap = (name: string | RegExp) =>
  fireEvent.click(screen.getByRole("button", { name }));

it("asks Didi to sign in, and asks the service nothing more until then", async () => {
  answer = refuses;
  await openApp();
  const link = screen.getByRole("link", { name: "Sign in with Google" });
  expect(link.getAttribute("href")).toBe("/api/app/sign-in/google");
  await pass(ASK_EVERY_MS * 3);
  expect(requests).toHaveLength(1);
});

it("opens on what needs Didi, with every request and where to answer it", async () => {
  await openApp();
  const log = screen.getByRole("log", { name: "Main chat" });
  within(log).getByText("One thing needs you.");
  within(log).getByText("Pick a design");
  within(log).getByText(/May it read docs.example.com/);
  const link = within(log).getByRole("link", { name: "Answer in Windmill" });
  expect(link.getAttribute("href")).toBe("https://windmill.example.com/answer");
});

it("answers what is running from the real work, and offers no message box", async () => {
  await openApp();
  tap("What is running?");
  await pass();
  const log = screen.getByRole("log", { name: "Main chat" });
  within(log).getByText("One build is moving along.");
  within(log).getByText("Send a copy of each answer");
  expect(screen.queryByLabelText("Message")).toBeNull();
  screen.getByText(/Chatting with the team comes next/);
});

it("says which builds wait for their next step", async () => {
  answer = sends({
    ...SENT,
    works: SENT.works.map((work) => ({ ...work, working: false })),
  });
  await openApp();
  tap("What is running?");
  await pass();
  screen.getByText("Nothing is building right now. One build waits for its next step.");
});

it("answers in the thread where it was asked", async () => {
  await openApp("/thread/w2");
  tap("What needs me?");
  await pass();
  within(screen.getByRole("log", { name: "Thread" })).getByText("One thing needs you.");
});

it("shows all the work on the dashboard, and what each piece waits for", async () => {
  await openApp("/dashboard");
  tap("List");
  screen.getByText("Weekly summary of the checks");
  screen.getByText("Waiting for the team");
  expect(
    screen.queryByText("Nothing settled yet. It fills in as you answer."),
  ).toBeNull();
});

it.each(["/insights", "/log"])("says %s has no real data yet", async (path) => {
  await openApp(path);
  screen.getByText("Not here yet");
});

it("shows the real settings and lets none of them be changed", async () => {
  await openApp("/settings");
  const pause = screen.getByRole<HTMLButtonElement>("switch", {
    name: "Pause everything",
  });
  expect(pause.disabled).toBe(true);
  const stuck = screen.getByLabelText<HTMLSelectElement>(
    "Tell me when a build is stuck",
  );
  expect(stuck.disabled).toBe(true);
  expect(stuck.selectedOptions[0]?.textContent).toBe("45 minutes");
});

it("signs out, and shows nothing that was still on its way", async () => {
  await openApp("/settings");
  let arrive: (response: Response) => void = () => {};
  const late = new Promise<Response>((resolve) => (arrive = resolve));
  vi.stubGlobal("fetch", (path: string, init?: RequestInit) =>
    init?.method === "POST"
      ? Promise.resolve(new Response(null, { status: 204 }))
      : path.endsWith("/workspace")
        ? late
        : Promise.reject(new Error(path)),
  );
  await pass(ASK_EVERY_MS);
  tap("Sign out");
  await pass();
  screen.getByRole("link", { name: "Sign in with Google" });
  arrive(sends(SENT)());
  await pass();
  screen.getByRole("link", { name: "Sign in with Google" });
});

it("asks every few seconds, and shows what changed", async () => {
  await openApp("/dashboard");
  answer = () => new Response(null, { status: 304 });
  await pass(ASK_EVERY_MS);
  expect(new Headers(requests[1]?.init?.headers).get("if-none-match")).toBe('"one"');
  screen.getByText("Weekly summary of the checks");
  answer = sends({ ...SENT, works: [] }, '"two"');
  await pass(ASK_EVERY_MS);
  screen.getByText("Nothing needs you");
});

it("stops asking while the app is not on screen", async () => {
  await openApp();
  hidden = true;
  await pass(ASK_EVERY_MS * 5);
  expect(requests).toHaveLength(1);
  hidden = false;
  fireEvent(document, new Event("visibilitychange"));
  await pass();
  expect(requests).toHaveLength(2);
});

it("says when Foreman does not answer, keeps what it had, and recovers", async () => {
  await openApp("/dashboard");
  answer = () => {
    throw new TypeError("offline");
  };
  await pass(ASK_EVERY_MS);
  screen.getByText(/Foreman does not answer/);
  screen.getByText("Weekly summary of the checks");
  answer = sends(SENT);
  await pass(ASK_EVERY_MS);
  expect(screen.queryByText(/Foreman does not answer/)).toBeNull();
});

it("says when Foreman does not answer at all", async () => {
  answer = () => new Response("", { status: 502 });
  await openApp();
  screen.getByRole("heading", { name: "Foreman does not answer" });
});
