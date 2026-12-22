import type { GalleryEntry } from "../../gallery/lib/types.js";
import { Icon } from "./Icon.js";

export const iconGallery: GalleryEntry = {
  id: "icon",
  title: "Icon",
  component: Icon as GalleryEntry["component"],
  variants: [
    { name: "Menu", props: { name: "menu" } },
    { name: "Chevron, open", props: { name: "chevron", flipped: true } },
    { name: "Settings", props: { name: "settings" } },
  ],
};
