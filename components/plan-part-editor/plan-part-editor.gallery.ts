import type { GalleryEntry } from "../../gallery/lib/types.js";
import { PlanPartEditor } from "./PlanPartEditor.js";

export const planPartEditorGallery: GalleryEntry = {
  id: "plan-part-editor",
  title: "PlanPartEditor",
  component: PlanPartEditor as GalleryEntry["component"],
  variants: [
    {
      name: "Written by the Council",
      props: {
        label: "Direction",
        value: "A visitor understands form-trial in ten seconds.",
      },
    },
    {
      name: "Edited by hand",
      props: {
        label: "Title",
        value: "Add a How it works section",
        editedByHand: true,
      },
    },
  ],
};
