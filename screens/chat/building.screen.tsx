import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatPage, type ChatPageProps } from "../../src/ui/ChatPage.js";
import { chatProps } from "../sample-workspace.js";

export const screen: ScreenEntry<ChatPageProps> = {
  id: "chat/building",
  title: "Chat: a build in its thread",
  component: ChatPage,
  props: chatProps("weekly-cost"),
};
