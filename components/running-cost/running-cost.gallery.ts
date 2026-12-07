import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { RunningCost } from "./RunningCost.js";

export const runningCostGallery: GalleryEntry = {
  id: "running-cost",
  title: "RunningCost",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: RunningCost as GalleryEntry["component"],
  variants: [
    {
      name: "line",
      props: {
        variant: "line",
        usd: 0.42,
        caption: "this chat",
        state: "default",
      },
    },
    {
      name: "loading",
      props: {
        variant: "line",
        usd: 0,
        state: "loading",
      },
    },
    {
      name: "error",
      props: {
        variant: "line",
        usd: 0,
        state: "error",
      },
    },
    {
      name: "offline",
      props: {
        variant: "line",
        usd: 0,
        state: "offline",
      },
    },
  ],
};
