import type { GalleryEntry } from "../../gallery/lib/types.js";
import { PlanCard } from "./PlanCard.js";

export const planCardGallery: GalleryEntry = {
  id: "plan-card",
  title: "PlanCard",
  component: PlanCard as GalleryEntry["component"],
  variants: [
    {
      name: "Filled in",
      props: {
        title: "Add a How it works section",
        plan: "Three short steps under the headline: write the form, share the link, read the answers.",
        direction: "A visitor understands form-trial in ten seconds.",
        needsDidi: true,
      },
    },
    {
      name: "Just started",
      props: { title: "", plan: "", direction: "", needsDidi: null },
    },
  ],
};
