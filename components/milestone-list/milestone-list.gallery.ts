import type { GalleryEntry } from "../../gallery/lib/types.js";
import { MilestoneList } from "./MilestoneList.js";

export const milestoneListGallery: GalleryEntry = {
  id: "milestone-list",
  title: "MilestoneList",
  component: MilestoneList as GalleryEntry["component"],
  variants: [
    {
      name: "Needs Didi",
      props: {
        lines: [
          { id: "1", text: "Accepted by the Council", state: "done" },
          { id: "2", text: "Pick one of two designs", state: "needs-didi" },
        ],
      },
    },
    {
      name: "Stuck",
      props: {
        lines: [
          { id: "1", text: "Split into 2 items by Triage", state: "done" },
          { id: "2", text: "Item 1 failed its checks twice", state: "stuck" },
        ],
      },
    },
  ],
};
