import { Button } from "../../components/button/Button.js";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import { PersonaAvatar } from "../../components/persona-avatar/PersonaAvatar.js";
import {
  LinkRow,
  SelectRow,
  SettingsGroup,
  SwitchRow,
  ValueRow,
} from "../../components/settings-group/SettingsGroup.js";
import type { SettingsChange } from "../workspace/client.js";
import { costBy, formatUsd } from "../workspace/costs.js";
import { PERSONA_NAMES, type Persona } from "../workspace/personas.js";
import type { Project, Workspace } from "../workspace/types.js";
import "./pages.css";

/** `auto` follows the phone. */
export type Appearance = "auto" | "light" | "dark";

const APPEARANCES: { value: Appearance; label: string }[] = [
  { value: "auto", label: "Same as phone" },
  { value: "light", label: "Light" },
  { value: "dark", label: "Dark" },
];
const STUCK_TIMES = [
  { value: 30, label: "30 minutes" },
  { value: 60, label: "1 hour" },
  { value: 120, label: "2 hours" },
];
const minutesLabel = (minutes: number) => `${minutes} minutes`;
const triesLabel = (tries: number) => `${tries} tries`;
const spendLabel = (usd: number) => `$${usd}`;
const TRIES = [2, 3, 5].map((value) => ({ value, label: triesLabel(value) }));
const SPENDS = [10, 25, 50].map((value) => ({ value, label: spendLabel(value) }));

type NumberOption = { value: number; label: string };

/** The choices, with what is set now among them even when it is not one of them. */
function withCurrent(
  options: NumberOption[],
  current: number | null,
  labelOf: (value: number) => string,
): NumberOption[] {
  if (current === null) return options;
  if (options.some(({ value }) => value === current)) return options;
  return [...options, { value: current, label: labelOf(current) }];
}

function ReadOnlyNote() {
  return (
    <p className="page-note">
      These are the real settings. Changing them here comes later.
    </p>
  );
}

const TEAM: { persona: Persona; does: string }[] = [
  { persona: "product", does: "Shapes the idea and leads the talk" },
  { persona: "designer", does: "Draws the screens and how it feels" },
  { persona: "developer", does: "Builds it and keeps the code clean" },
  { persona: "quality", does: "Tests it and tries to break it" },
];

export type SettingsPageProps = {
  workspace: Workspace;
  appearance: Appearance;
  error?: string;
  onChange: (change: SettingsChange) => void;
  onAppearance: (appearance: Appearance) => void;
  onOpenProject: (projectId: string) => void;
  onOpenLog: () => void;
  onSignOut?: () => void;
  onClose: () => void;
};

/** What holds for every project. */
export function SettingsPage({
  workspace: { settings, projects, readOnly },
  appearance,
  error,
  onChange,
  onAppearance,
  onOpenProject,
  onOpenLog,
  onSignOut,
  onClose,
}: SettingsPageProps) {
  return (
    <div className="page">
      <PageHeader
        title="Settings"
        start={{ icon: "back", label: "Back", onClick: onClose }}
      />
      <main className="page-body">
        {error !== undefined && (
          <p className="page-error" role="alert">
            {error}
          </p>
        )}
        {readOnly && <ReadOnlyNote />}
        <SettingsGroup title="Work">
          <SwitchRow
            label="Pause everything"
            hint="Nothing new starts, in any project"
            on={settings.paused}
            disabled={readOnly}
            onChange={(paused) => onChange({ paused })}
          />
          <SelectRow
            label="Tell me when a build is stuck"
            hint="This alert is not built yet"
            options={withCurrent(STUCK_TIMES, settings.stuckAfterMinutes, minutesLabel)}
            disabled={readOnly}
            value={settings.stuckAfterMinutes}
            onChange={(stuckAfterMinutes) => onChange({ stuckAfterMinutes })}
          />
          <SelectRow
            label="Failed tries before the team steps in"
            options={withCurrent(TRIES, settings.failedTries, triesLabel)}
            disabled={readOnly}
            value={settings.failedTries}
            onChange={(failedTries) => onChange({ failedTries })}
          />
          <ValueRow
            label="Documentation sites the team may read"
            value={`${settings.docsSites} sites`}
          />
        </SettingsGroup>
        <SettingsGroup title="Money">
          <SelectRow
            label="Call me when a day passes"
            hint="Work keeps going. This call is not built yet"
            options={withCurrent(SPENDS, settings.dailySpendUsd, spendLabel)}
            disabled={readOnly}
            value={settings.dailySpendUsd}
            onChange={(dailySpendUsd) => onChange({ dailySpendUsd })}
          />
        </SettingsGroup>
        <SettingsGroup title="Always yours">
          <ValueRow
            label="Settling a plan"
            hint="Nothing builds without your tap"
            value="You"
          />
          <ValueRow label="Picking a design" value="You" />
          <ValueRow label="Releasing to real users" value="You" />
        </SettingsGroup>
        <SettingsGroup title="The team">
          {TEAM.map(({ persona, does }) => (
            <div key={persona} className="team-member">
              <PersonaAvatar persona={persona} size="large" />
              <p>
                <b>{PERSONA_NAMES[persona]}</b>
                {does}
              </p>
            </div>
          ))}
        </SettingsGroup>
        <SettingsGroup title="App">
          <SelectRow
            label="Light or dark"
            options={APPEARANCES}
            value={appearance}
            onChange={onAppearance}
          />
          {onSignOut && <LinkRow label="Sign out" onOpen={onSignOut} />}
        </SettingsGroup>
        <SettingsGroup title="For developers">
          <LinkRow
            label="Developer log"
            hint="What happened behind the scenes"
            onOpen={onOpenLog}
          />
        </SettingsGroup>
        <SettingsGroup title="Projects">
          {projects.map(({ id, name }) => (
            <LinkRow key={id} label={name} onOpen={() => onOpenProject(id)} />
          ))}
        </SettingsGroup>
      </main>
    </div>
  );
}

export type ProjectSettingsPageProps = {
  workspace: Workspace;
  project: Project;
  error?: string;
  onPause: (paused: boolean) => void;
  onForget: () => void;
  onClose: () => void;
};

/** One project. In version 1 only its own pause can be set (Foreman's ADR 0125, choice 3). */
export function ProjectSettingsPage({
  workspace: { settings, pausedProjectIds, costs, readOnly },
  project,
  error,
  onPause,
  onForget,
  onClose,
}: ProjectSettingsPageProps) {
  const weekUsd = costBy(costs, "projectId", [project.id])[0]?.usd ?? 0;
  const registries = project.packageRegistries.join(", ");
  return (
    <div className="page">
      <PageHeader
        title={project.name}
        subtitle="Project settings"
        start={{ icon: "back", label: "Back", onClick: onClose }}
      />
      <main className="page-body">
        {error !== undefined && (
          <p className="page-error" role="alert">
            {error}
          </p>
        )}
        {readOnly && <ReadOnlyNote />}
        <SettingsGroup title="Work">
          <SwitchRow
            label="Pause this project"
            hint={
              settings.paused
                ? "Everything is paused already"
                : "Other projects keep going"
            }
            on={settings.paused || pausedProjectIds.includes(project.id)}
            disabled={settings.paused || readOnly}
            onChange={onPause}
          />
        </SettingsGroup>
        <p className="page-note">
          The rest follows the overall settings. Pause everything always wins.
        </p>
        <SettingsGroup title="Safety">
          <ValueRow
            label="Releasing to real users"
            hint="This cannot be turned off"
            value="Always asks you"
          />
          {project.holdsPersonalData !== null && (
            <ValueRow
              label="Holds personal data"
              value={project.holdsPersonalData ? "Yes" : "No"}
            />
          )}
          <ValueRow
            label="May download packages from"
            value={registries === "" ? "Nowhere" : registries}
          />
        </SettingsGroup>
        <SettingsGroup title="About">
          <ValueRow label="Runs on" value={project.hosting} />
          <ValueRow
            label="File storage"
            value={project.hasFileStorage ? "On" : "Off"}
          />
          {!readOnly && <ValueRow label="Cost this week" value={formatUsd(weekUsd)} />}
        </SettingsGroup>
        <SettingsGroup title="What the team remembers">
          {project.memory === null ? (
            <ValueRow
              label="Nothing yet"
              hint="Short notes from past chats show here"
              value=""
            />
          ) : (
            <div className="team-memory">
              <p>{project.memory}</p>
              <p className="page-quiet">Written by the team, not approved by you.</p>
              <Button label="Forget this" variant="quiet" wide onClick={onForget} />
            </div>
          )}
        </SettingsGroup>
      </main>
    </div>
  );
}
