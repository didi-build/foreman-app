import type { GalleryEntry } from "../../gallery/lib/types.js";
import { CountBadge } from "./CountBadge.js";

export const countBadgeGallery: GalleryEntry = {
  id: "count-badge",
  title: "Count badge",
  component: CountBadge as GalleryEntry["component"],
  variants: [
    { name: "One", props: { count: 1 } },
    { name: "Many", props: { count: 12 } },
  ],
};
