import type { GalleryEntry } from "../../gallery/lib/types.js";
import { CostCard } from "./CostCard.js";

export const costCardGallery: GalleryEntry = {
  id: "cost-card",
  title: "Cost card",
  component: CostCard as GalleryEntry["component"],
  variants: [
    {
      name: "This week",
      props: {
        totalUsd: 4.72,
        byProject: [
          { name: "foreman-app", usd: 3.2 },
          { name: "form-trial", usd: 1.52 },
        ],
      },
    },
    {
      name: "Nothing spent",
      props: { totalUsd: 0, byProject: [{ name: "launchpad", usd: 0 }] },
    },
  ],
};
