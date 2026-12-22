import type { GalleryEntry } from "../../gallery/lib/types.js";
import { CouncilMessage } from "./CouncilMessage.js";

export const councilMessageGallery: GalleryEntry = {
  id: "council-message",
  title: "CouncilMessage",
  component: CouncilMessage as GalleryEntry["component"],
  variants: [
    { name: "Plain", props: { text: "I added that to the plan." } },
    {
      name: "With looked at tags",
      props: {
        text: "I have started the plan card with your idea.",
        lookedAt: ["the product direction", "past plans", "the repo map"],
      },
    },
  ],
};
