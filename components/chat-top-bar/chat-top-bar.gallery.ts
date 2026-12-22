import type { GalleryEntry } from "../../gallery/lib/types.js";
import { ChatTopBar } from "./ChatTopBar.js";

export const chatTopBarGallery: GalleryEntry = {
  id: "chat-top-bar",
  title: "ChatTopBar",
  component: ChatTopBar as GalleryEntry["component"],
  variants: [
    {
      name: "With cost",
      props: { title: "foreman-app", backLabel: "Back", costUsd: 0.42 },
    },
    { name: "Without cost", props: { title: "Plan", backLabel: "Close" } },
  ],
};
