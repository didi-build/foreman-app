import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatScreen, type ChatScreenProps } from "../../src/chat/ui/ChatScreen.js";
import { emptyChat, ignore } from "./sample-chat.js";

export const screen: ScreenEntry<ChatScreenProps> = {
  id: "chat/new",
  title: "Chat: a new chat",
  component: ChatScreen,
  props: {
    chat: emptyChat,
    onBack: ignore,
    onReply: ignore,
    onOpenPlan: ignore,
    onSubmit: ignore,
  },
};
