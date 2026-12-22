import type { GalleryEntry } from "../../gallery/lib/types.js";
import { QuestionCard } from "./QuestionCard.js";

export const questionCardGallery: GalleryEntry = {
  id: "question-card",
  title: "QuestionCard",
  component: QuestionCard as GalleryEntry["component"],
  variants: [
    {
      name: "Three choices",
      props: {
        prompt: "How big should the first version be?",
        choices: [
          { id: "slice", label: "The smallest slice I can try", recommended: true },
          { id: "whole", label: "The whole thing in one plan" },
          { id: "design", label: "Only a design I can react to" },
        ],
      },
    },
  ],
};
