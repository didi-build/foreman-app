import type { GalleryEntry } from "../../gallery/lib/types.js";
import { DidiMessage } from "./DidiMessage.js";

export const didiMessageGallery: GalleryEntry = {
  id: "didi-message",
  title: "DidiMessage",
  component: DidiMessage as GalleryEntry["component"],
  variants: [
    { name: "Short", props: { text: "The smallest slice I can try" } },
    {
      name: "Long",
      props: {
        text: "Add a dark theme to the settings page. Add a dark theme to the settings page. Add a dark theme to the settings page. Add a dark theme to the settings page.",
      },
    },
  ],
};
