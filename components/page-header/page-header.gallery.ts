import type { GalleryEntry } from "../../gallery/lib/types.js";
import { PageHeader } from "./PageHeader.js";

export const pageHeaderGallery: GalleryEntry = {
  id: "page-header",
  title: "Page header",
  component: PageHeader as GalleryEntry["component"],
  variants: [
    {
      name: "With a count",
      props: {
        title: "Foreman",
        subtitle: "2 building, 1 waiting for you",
        start: { icon: "menu", label: "Menu", count: 1 },
      },
    },
    {
      name: "With an end button",
      props: {
        title: "Dashboard",
        start: { icon: "back", label: "Back" },
        end: { icon: "settings", label: "Settings" },
      },
    },
  ],
};
