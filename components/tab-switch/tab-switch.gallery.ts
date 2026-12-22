import type { GalleryEntry } from "../../gallery/lib/types.js";
import { TabSwitch } from "./TabSwitch.js";

export const tabSwitchGallery: GalleryEntry = {
  id: "tab-switch",
  title: "Tab switch",
  component: TabSwitch as GalleryEntry["component"],
  variants: [
    {
      name: "Dashboard views",
      props: {
        label: "View",
        value: "needs-me",
        options: [
          { value: "needs-me", label: "Needs me", count: 1 },
          { value: "list", label: "List" },
          { value: "board", label: "Board" },
        ],
      },
    },
  ],
};
