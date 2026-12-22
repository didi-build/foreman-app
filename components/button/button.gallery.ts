import type { GalleryEntry } from "../../gallery/lib/types.js";
import { Button } from "./Button.js";

export const buttonGallery: GalleryEntry = {
  id: "button",
  title: "Button",
  component: Button as GalleryEntry["component"],
  variants: [
    { name: "Primary", props: { label: "Submit plan" } },
    { name: "Quiet", props: { label: "Edit", variant: "quiet" } },
    { name: "Disabled", props: { label: "Send", disabled: true } },
  ],
};
