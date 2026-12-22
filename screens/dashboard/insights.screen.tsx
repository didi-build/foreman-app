import type { ScreenEntry } from "../../gallery/lib/types.js";
import { InsightsPage, type InsightsPageProps } from "../../src/ui/InsightsPage.js";
import { ignore, SAMPLE_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<InsightsPageProps> = {
  id: "dashboard/insights",
  title: "Insights",
  component: InsightsPage,
  props: { workspace: SAMPLE_WORKSPACE, startsOpen: true, onClose: ignore },
};
