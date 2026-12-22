import type { ScreenEntry } from "../../gallery/lib/types.js";
import { DashboardPage, type DashboardPageProps } from "../../src/ui/DashboardPage.js";
import { ignore, NO_ACTIONS, SAMPLE_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<DashboardPageProps> = {
  id: "dashboard/needs-me",
  title: "Dashboard: what needs you",
  component: DashboardPage,
  props: {
    workspace: SAMPLE_WORKSPACE,
    actions: NO_ACTIONS,
    onFilter: ignore,
    onOpenSettings: ignore,
    onClose: ignore,
  },
};
