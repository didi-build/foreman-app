import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatPage, type ChatPageProps } from "../../src/ui/ChatPage.js";
import { MAIN_CHAT } from "../../src/workspace/types.js";
import { LIVE_WORKSPACE } from "../live-workspace.js";
import { chatProps } from "../sample-workspace.js";

export const screen: ScreenEntry<ChatPageProps> = {
  id: "chat/live",
  title: "Chat: real work, before live planning",
  component: ChatPage,
  props: chatProps(MAIN_CHAT, LIVE_WORKSPACE),
};
