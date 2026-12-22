import type { ScreenEntry } from "../../gallery/lib/types.js";
import { ChatScreen, type ChatScreenProps } from "../../src/chat/ui/ChatScreen.js";
import { chatReady, ignore } from "./sample-chat.js";

export const screen: ScreenEntry<ChatScreenProps> = {
  id: "chat/ready",
  title: "Chat: ready to submit",
  component: ChatScreen,
  props: {
    chat: chatReady,
    onBack: ignore,
    onReply: ignore,
    onOpenPlan: ignore,
    onSubmit: ignore,
  },
};
