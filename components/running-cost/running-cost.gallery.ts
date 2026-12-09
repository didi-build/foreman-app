import specMarkdown from "../../design/gallery/running-cost/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { RunningCost } from "./RunningCost.js";

export const runningCostGallery: GalleryEntry = {
  id: "running-cost",
  title: "RunningCost",
  specPath: "design/gallery/running-cost/spec.md",
  specMarkdown,
  component: RunningCost as GalleryEntry["component"],
  variants: [
    {
      name: "Default",
      props: {
        cost: 0.42,
      },
    },
    {
      name: "Loading",
      props: {
        loading: true,
      },
    },
    {
      name: "Error",
      props: {
        error: true,
      },
    },
    {
      name: "Offline",
      props: {
        offline: true,
      },
    },
  ],
};
