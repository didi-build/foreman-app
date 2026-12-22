import type { GalleryEntry } from "../../gallery/lib/types.js";
import { BottomTabs } from "./BottomTabs.js";

export const bottomTabsGallery: GalleryEntry = {
  id: "bottom-tabs",
  title: "BottomTabs",
  component: BottomTabs as GalleryEntry["component"],
  variants: [
    {
      name: "Chat only",
      props: { tabs: [{ label: "Chat", href: "/", current: true }] },
    },
  ],
};
