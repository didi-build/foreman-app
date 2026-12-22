import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatPage, type ChatPageProps } from "../../src/ui/ChatPage.js";
import { chatProps, READY_WORKSPACE } from "../sample-workspace.js";

export const screen: ScreenEntry<ChatPageProps> = {
  id: "chat/ready",
  title: "Chat: a plan ready to build",
  component: ChatPage,
  props: chatProps("edit-answers", READY_WORKSPACE),
};
