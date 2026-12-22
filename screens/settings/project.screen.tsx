import type { ScreenEntry } from "../../gallery/lib/types.js";
import {
  ProjectSettingsPage,
  type ProjectSettingsPageProps,
} from "../../src/ui/SettingsPage.js";
import { ignore, SAMPLE_WORKSPACE } from "../sample-workspace.js";

const [project] = SAMPLE_WORKSPACE.projects;
if (project === undefined) throw new Error("The sample has no project");

export const screen: ScreenEntry<ProjectSettingsPageProps> = {
  id: "settings/project",
  title: "Settings: one project",
  component: ProjectSettingsPage,
  props: {
    workspace: SAMPLE_WORKSPACE,
    project,
    onPause: ignore,
    onForget: ignore,
    onClose: ignore,
  },
};
