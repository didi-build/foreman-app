import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatPage, type ChatPageProps } from "../../src/ui/ChatPage.js";
import { chatProps, PLANNING_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<ChatPageProps> = {
  id: "chat/planning",
  title: "Chat: planning in a thread",
  component: ChatPage,
  props: chatProps("edit-answers", PLANNING_WORKSPACE),
};
