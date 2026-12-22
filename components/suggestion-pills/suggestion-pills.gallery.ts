import type { GalleryEntry } from "../../gallery/lib/types.js";
import { SuggestionPills } from "./SuggestionPills.js";

export const suggestionPillsGallery: GalleryEntry = {
  id: "suggestion-pills",
  title: "Suggestion pills",
  component: SuggestionPills as GalleryEntry["component"],
  variants: [
    {
      name: "Main chat",
      props: {
        pills: [
          { label: "Pick a design" },
          { label: "What needs me?" },
          { label: "What is running?" },
        ],
      },
    },
  ],
};
