// The app's routes: each reads the workspace through the client and hands plain data to a page.
import { useEffect, useState } from "react";
import { Route, Routes, useNavigate, useParams } from "react-router-dom";
import { Button } from "../../components/button/Button.js";
import { SideMenu } from "../../components/side-menu/SideMenu.js";
import { ChatPage } from "../ui/ChatPage.js";
import { DashboardPage } from "../ui/DashboardPage.js";
import { InsightsPage } from "../ui/InsightsPage.js";
import { LogPage } from "../ui/LogPage.js";
import {
  ProjectSettingsPage,
  SettingsPage,
  type SettingsPageProps,
} from "../ui/SettingsPage.js";
import { NotYetPage, OpeningPage, SignInPage } from "../ui/StatusPages.js";
import type { WorkActions } from "../ui/WorkCardFor.js";
import type { ForemanClient, Trouble } from "../workspace/client.js";
import { MAIN_CHAT, type LogEvent, type Workspace } from "../workspace/types.js";
import { needingDidi } from "../workspace/work.js";
import { useAppearance } from "./appearance.js";

export type AppProps = {
  client: ForemanClient;
  notice?: string;
  /** Where signing in starts, for a client that needs it. */
  signInUrl?: string;
};

const ACTION_FAILED = "That did not go through. Try again.";

const paths = {
  chat: "/",
  thread: (workId: string) => `/thread/${workId}`,
  dashboard: (projectId = "") => `/dashboard/${projectId}`,
  insights: "/insights",
  settings: (projectId = "") => `/settings/${projectId}`,
  log: "/log",
};

function useWorkspace(client: ForemanClient) {
  const [workspace, setWorkspace] = useState<Workspace>();
  const [trouble, setTrouble] = useState<Trouble | null>(null);
  useEffect(() => client.follow(setWorkspace, setTrouble), [client]);
  return { workspace, trouble };
}

/** Runs a client command and keeps a plain message when it fails. */
function useAction() {
  const [error, setError] = useState<string>();
  function run(action: Promise<void>) {
    setError(undefined);
    action.catch(() => setError(ACTION_FAILED));
  }
  return { error, run };
}

/** Goes back to where Didi came from, or to `fallback` when the app was opened here. */
function useGoBack(fallback: string) {
  const navigate = useNavigate();
  return () => {
    const { idx = 0 } = (window.history.state ?? {}) as { idx?: number };
    if (idx > 0) void navigate(-1);
    else void navigate(fallback);
  };
}

async function copyEvent({ at, text, details }: LogEvent): Promise<boolean> {
  const lines = Object.entries(details).map(([name, value]) => `${name}: ${value}`);
  try {
    await navigator.clipboard.writeText([`${at} ${text}`, ...lines].join("\n"));
    return true;
  } catch {
    return false;
  }
}

type RouteProps = {
  client: ForemanClient;
  workspace: Workspace;
};

function MissingPage() {
  const navigate = useNavigate();
  return (
    <div className="page">
      <main className="page-body">
        <div className="page-empty">
          <h2>There is nothing here</h2>
          <p>It may have been finished or removed.</p>
        </div>
        <Button label="Open the chat" onClick={() => navigate(paths.chat)} />
      </main>
    </div>
  );
}

function useWorkActions(
  client: ForemanClient,
  run: (action: Promise<void>) => void,
): WorkActions {
  const navigate = useNavigate();
  return {
    onBuild: (workId, planVersion) => run(client.buildPlan(workId, planVersion)),
    onPickDesign: (workId, option) => run(client.pickDesign(workId, option)),
    onOpenThread: (workId) => navigate(paths.thread(workId)),
    onChangePlan: (workId) => navigate(paths.thread(workId)),
  };
}

function Menu({ workspace, onClose }: { workspace: Workspace; onClose: () => void }) {
  const navigate = useNavigate();
  const open = (path: string) => () => navigate(path);
  return (
    <div className="menu-overlay">
      <SideMenu
        sections={[
          { label: "Chat", current: true, onOpen: onClose },
          {
            label: "Dashboard",
            count: needingDidi(workspace).length,
            onOpen: open(paths.dashboard()),
          },
          { label: "Insights", onOpen: open(paths.insights) },
          { label: "Settings", onOpen: open(paths.settings()) },
        ]}
        projects={workspace.projects.map(({ id, name }) => ({
          label: name,
          count: needingDidi(workspace, id).length,
          onOpen: open(paths.dashboard(id)),
        }))}
        onClose={onClose}
      />
    </div>
  );
}

type Drafts = Record<string, string>;

function ChatRoute({
  client,
  workspace,
  notice,
  drafts,
  onDraftChange,
}: RouteProps & {
  notice?: string;
  drafts: Drafts;
  onDraftChange: (conversationId: string, text: string) => void;
}) {
  const { workId: conversationId = MAIN_CHAT } = useParams();
  const navigate = useNavigate();
  const { error, run } = useAction();
  const actions = useWorkActions(client, run);
  const [menuOpen, setMenuOpen] = useState(false);
  if (workspace.conversations[conversationId] === undefined) return <MissingPage />;

  function send(text: string) {
    run(client.sendMessage(conversationId, text));
  }

  return (
    <>
      <div inert={menuOpen}>
        <ChatPage
          key={conversationId}
          workspace={workspace}
          conversationId={conversationId}
          draft={drafts[conversationId] ?? ""}
          notice={conversationId === MAIN_CHAT ? notice : undefined}
          error={error}
          actions={actions}
          onDraftChange={(text) => onDraftChange(conversationId, text)}
          onSend={send}
          onOpenMenu={() => setMenuOpen(true)}
          onOpenMainChat={() => navigate(paths.chat)}
        />
      </div>
      {menuOpen && <Menu workspace={workspace} onClose={() => setMenuOpen(false)} />}
    </>
  );
}

function DashboardRoute({ client, workspace }: RouteProps) {
  const { projectId } = useParams();
  const navigate = useNavigate();
  const { error, run } = useAction();
  const actions = useWorkActions(client, run);
  return (
    <DashboardPage
      workspace={workspace}
      projectId={projectId}
      actions={actions}
      error={error}
      onFilter={(id) => navigate(paths.dashboard(id), { replace: true })}
      onOpenSettings={() => navigate(paths.settings(projectId))}
      onClose={() => navigate(paths.chat)}
    />
  );
}

function SettingsRoute({
  client,
  workspace,
  appearance,
  onAppearance,
}: RouteProps & Pick<SettingsPageProps, "appearance" | "onAppearance">) {
  const { projectId } = useParams();
  const navigate = useNavigate();
  const goBack = useGoBack(projectId === undefined ? paths.chat : paths.settings());
  const { error, run } = useAction();
  if (projectId === undefined) {
    return (
      <SettingsPage
        workspace={workspace}
        appearance={appearance}
        error={error}
        onChange={(change) => run(client.changeSettings(change))}
        onAppearance={onAppearance}
        onOpenProject={(id) => navigate(paths.settings(id))}
        onOpenLog={() => navigate(paths.log)}
        onSignOut={client.signOut && (() => run(client.signOut!()))}
        onClose={goBack}
      />
    );
  }
  const project = workspace.projects.find(({ id }) => id === projectId);
  if (project === undefined) return <MissingPage />;
  return (
    <ProjectSettingsPage
      workspace={workspace}
      project={project}
      error={error}
      onPause={(paused) => run(client.pauseProject(projectId, paused))}
      onForget={() => run(client.forgetMemory(projectId))}
      onClose={goBack}
    />
  );
}

export function App({ client, notice, signInUrl = "" }: AppProps) {
  const { workspace, trouble } = useWorkspace(client);
  const [drafts, setDrafts] = useState<Drafts>({});
  const [appearance, setAppearance] = useAppearance();
  const closeInsights = useGoBack(paths.chat);
  const closeLog = useGoBack(paths.settings());
  if (trouble === "signed-out") return <SignInPage signInUrl={signInUrl} />;
  if (workspace === undefined) {
    return <OpeningPage unreachable={trouble === "unreachable"} />;
  }

  const route = { client, workspace };
  const chat = (
    <ChatRoute
      {...route}
      notice={notice}
      drafts={drafts}
      onDraftChange={(id, text) => setDrafts((before) => ({ ...before, [id]: text }))}
    />
  );
  const { readOnly } = workspace;
  return (
    <div className="app-frame">
      {trouble === "unreachable" && (
        <p className="page-unreachable" role="status">
          Foreman does not answer. This is what it last said.
        </p>
      )}
      <Routes>
        <Route path="/" element={chat} />
        <Route path="/thread/:workId" element={chat} />
        <Route path="/dashboard/:projectId?" element={<DashboardRoute {...route} />} />
        <Route
          path="/insights"
          element={
            readOnly ? (
              <NotYetPage
                title="Insights"
                text="Your real costs and the daily report come next."
                onClose={closeInsights}
              />
            ) : (
              <InsightsPage workspace={workspace} onClose={closeInsights} />
            )
          }
        />
        <Route
          path="/settings/:projectId?"
          element={
            <SettingsRoute
              {...route}
              appearance={appearance}
              onAppearance={setAppearance}
            />
          }
        />
        <Route
          path="/log"
          element={
            readOnly ? (
              <NotYetPage
                title="Developer log"
                text="The real log comes with the costs."
                onClose={closeLog}
              />
            ) : (
              <LogPage events={workspace.log} onCopy={copyEvent} onClose={closeLog} />
            )
          }
        />
        <Route path="*" element={<MissingPage />} />
      </Routes>
    </div>
  );
}
