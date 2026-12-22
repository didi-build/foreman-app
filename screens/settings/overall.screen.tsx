import type { ScreenEntry } from "../../gallery/lib/types.js";
import { SettingsPage, type SettingsPageProps } from "../../src/ui/SettingsPage.js";
import { ignore, SAMPLE_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<SettingsPageProps> = {
  id: "settings/overall",
  title: "Settings: every project",
  component: SettingsPage,
  props: {
    workspace: SAMPLE_WORKSPACE,
    appearance: "auto",
    onChange: ignore,
    onAppearance: ignore,
    onOpenProject: ignore,
    onOpenLog: ignore,
    onClose: ignore,
  },
};
