import type { ScreenEntry } from "../../gallery/lib/types.js";
import { PlanScreen, type PlanScreenProps } from "../../src/chat/ui/PlanScreen.js";
import { chatReady, ignore } from "./sample-chat.js";

export const screen: ScreenEntry<PlanScreenProps> = {
  id: "chat/plan",
  title: "Chat: the plan opened full screen",
  component: PlanScreen,
  props: { plan: chatReady.plan, editable: true, onEdit: ignore, onClose: ignore },
};
