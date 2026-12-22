import type { GalleryEntry } from "../../gallery/lib/types.js";
import { ExpandCard } from "./ExpandCard.js";

export const expandCardGallery: GalleryEntry = {
  id: "expand-card",
  title: "Expand card",
  component: ExpandCard as GalleryEntry["component"],
  variants: [
    {
      name: "Closed",
      props: { title: "Costs", headline: "$4.72", detail: "this week" },
    },
    {
      name: "Open",
      props: {
        title: "Costs",
        headline: "$4.72",
        detail: "this week",
        startsOpen: true,
        children: "What is inside",
      },
    },
  ],
};
