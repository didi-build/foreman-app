import type { GalleryEntry } from "../../gallery/lib/types.js";
import { DesignOptions } from "./DesignOptions.js";

export const designOptionsGallery: GalleryEntry = {
  id: "design-options",
  title: "Design options",
  component: DesignOptions as GalleryEntry["component"],
  variants: [
    {
      name: "Two layouts",
      props: { options: ["One step at a time", "Three in a row"] },
    },
  ],
};
