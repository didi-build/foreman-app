import type { GalleryEntry } from "../../gallery/lib/types.js";
import { SwitchRow } from "./SettingsGroup.js";

export const settingsGroupGallery: GalleryEntry = {
  id: "settings-group",
  title: "Settings row",
  component: SwitchRow as GalleryEntry["component"],
  variants: [
    {
      name: "Off",
      props: {
        label: "Pause everything",
        hint: "Nothing new starts, in any project",
        on: false,
      },
    },
    { name: "On", props: { label: "Pause everything", on: true } },
    {
      name: "Locked",
      props: {
        label: "Pause this project",
        hint: "Everything is paused already",
        on: true,
        disabled: true,
      },
    },
  ],
};
