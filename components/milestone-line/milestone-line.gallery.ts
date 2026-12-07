import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { MilestoneLine } from "./MilestoneLine.js";

export const milestoneLineGallery: GalleryEntry = {
  id: "milestone-line",
  title: "MilestoneLine",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: MilestoneLine as GalleryEntry["component"],
  variants: [
    {
      name: "completed",
      props: {
        variant: "completed",
        label: "Submit plan to Foreman",
        when: "2 min ago",
      },
    },
    {
      name: "running",
      props: {
        variant: "running",
        label: "Pull request opened",
        when: "just now",
      },
    },
    {
      name: "disabled",
      props: {
        variant: "running",
        label: "Pull request opened",
        when: "just now",
        disabled: true,
      },
    },
    {
      name: "offline",
      props: {
        variant: "running",
        label: "Pull request opened",
        when: "just now",
        offline: true,
      },
    },
  ],
};
