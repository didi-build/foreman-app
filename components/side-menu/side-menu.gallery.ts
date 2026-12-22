import type { GalleryEntry } from "../../gallery/lib/types.js";
import { SideMenu } from "./SideMenu.js";

export const sideMenuGallery: GalleryEntry = {
  id: "side-menu",
  title: "Side menu",
  component: SideMenu as GalleryEntry["component"],
  variants: [
    {
      name: "One thing waiting",
      props: {
        sections: [
          { label: "Chat", current: true },
          { label: "Dashboard", count: 1 },
          { label: "Insights" },
          { label: "Settings" },
        ],
        projects: [{ label: "foreman-app" }, { label: "form-trial", count: 1 }],
      },
    },
  ],
};
