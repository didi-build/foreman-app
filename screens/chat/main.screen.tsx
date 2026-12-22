import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatPage, type ChatPageProps } from "../../src/ui/ChatPage.js";
import { chatProps } from "../sample-workspace.js";

export const screen: ScreenEntry<ChatPageProps> = {
  id: "chat/main",
  title: "Chat: the main chat",
  component: ChatPage,
  props: chatProps(),
};
