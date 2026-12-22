import type { ScreenEntry } from "../../gallery/lib/types.js";
import { LogPage, type LogPageProps } from "../../src/ui/LogPage.js";
import { ignore, SAMPLE_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<LogPageProps> = {
  id: "settings/log",
  title: "Developer log",
  component: LogPage,
  props: { events: SAMPLE_WORKSPACE.log, onCopy: async () => true, onClose: ignore },
};
