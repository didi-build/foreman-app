import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatScreen, type ChatScreenProps } from "../../src/chat/ui/ChatScreen.js";
import { chatSubmitted, ignore } from "./sample-chat.js";

export const screen: ScreenEntry<ChatScreenProps> = {
  id: "chat/submitted",
  title: "Chat: submitted, with an item stuck",
  component: ChatScreen,
  props: {
    chat: chatSubmitted,
    onBack: ignore,
    onReply: ignore,
    onOpenPlan: ignore,
    onSubmit: ignore,
  },
};
