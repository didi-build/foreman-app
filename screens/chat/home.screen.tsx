import type { ScreenEntry } from "../../gallery/lib/types.js";
import { SAMPLE_PROJECTS } from "../../src/chat/sample/sample-data.js";
import { HomeScreen, type HomeScreenProps } from "../../src/chat/ui/HomeScreen.js";
import { ignore } from "./sample-chat.js";

export const screen: ScreenEntry<HomeScreenProps> = {
  id: "chat/home",
  title: "Chat: start a plan or open a chat",
  component: HomeScreen,
  props: {
    projects: SAMPLE_PROJECTS,
    chats: [
      {
        id: "1",
        projectSlug: "form-trial",
        title: "Add a How it works section",
        stage: "submitted",
        needsDidi: true,
      },
      {
        id: "2",
        projectSlug: "foreman-app",
        title: "Show a plan's likely cost",
        stage: "ready",
        needsDidi: false,
      },
    ],
    onStart: ignore,
    onOpenChat: ignore,
  },
};
