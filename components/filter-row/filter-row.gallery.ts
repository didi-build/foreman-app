import type { GalleryEntry } from "../../gallery/lib/types.js";
import { FilterRow } from "./FilterRow.js";

export const filterRowGallery: GalleryEntry = {
  id: "filter-row",
  title: "Filter row",
  component: FilterRow as GalleryEntry["component"],
  variants: [
    {
      name: "Projects",
      props: {
        label: "Project",
        value: "",
        options: [
          { value: "", label: "All projects" },
          { value: "form-trial", label: "form-trial", count: 1 },
        ],
      },
    },
  ],
};
