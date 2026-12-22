import type { GalleryEntry } from "../../gallery/lib/types.js";
import { Composer } from "./Composer.js";

export const composerGallery: GalleryEntry = {
  id: "composer",
  title: "Composer",
  component: Composer as GalleryEntry["component"],
  variants: [
    { name: "Empty", props: { placeholder: "Message Foreman", value: "" } },
    {
      name: "Writing",
      props: { placeholder: "Message Foreman", value: "Let people edit a form answer" },
    },
  ],
};
