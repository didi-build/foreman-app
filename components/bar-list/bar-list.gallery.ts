import type { GalleryEntry } from "../../gallery/lib/types.js";
import { BarList } from "./BarList.js";

export const barListGallery: GalleryEntry = {
  id: "bar-list",
  title: "Bar list",
  component: BarList as GalleryEntry["component"],
  variants: [
    {
      name: "By project",
      props: {
        bars: [
          { label: "foreman-app", value: 3.2, text: "$3.20" },
          { label: "form-trial", value: 1.52, text: "$1.52" },
        ],
      },
    },
    {
      name: "By persona",
      props: {
        bars: [
          { label: "Developer", value: 2.5, text: "$2.50", persona: "developer" },
          { label: "Quality", value: 1.2, text: "$1.20", persona: "quality" },
        ],
      },
    },
  ],
};
