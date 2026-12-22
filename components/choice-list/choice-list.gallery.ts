import type { GalleryEntry } from "../../gallery/lib/types.js";
import { ChoiceList } from "./ChoiceList.js";

export const choiceListGallery: GalleryEntry = {
  id: "choice-list",
  title: "Choice list",
  component: ChoiceList as GalleryEntry["component"],
  variants: [
    {
      name: "With a recommendation",
      props: {
        options: ["The smallest slice I can try", "The whole thing at once"],
        recommended: 0,
      },
    },
    {
      name: "Even choices",
      props: { options: ["foreman-app", "form-trial", "launchpad"] },
    },
  ],
};
