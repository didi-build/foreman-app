import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatScreen, type ChatScreenProps } from "../../src/chat/ui/ChatScreen.js";
import { chatInProgress, ignore } from "./sample-chat.js";

export const screen: ScreenEntry<ChatScreenProps> = {
  id: "chat/in-progress",
  title: "Chat: a question open",
  component: ChatScreen,
  props: {
    chat: chatInProgress,
    onBack: ignore,
    onReply: ignore,
    onOpenPlan: ignore,
    onSubmit: ignore,
  },
};
