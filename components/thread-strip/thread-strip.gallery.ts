import type { GalleryEntry } from "../../gallery/lib/types.js";
import { ThreadStrip } from "./ThreadStrip.js";

export const threadStripGallery: GalleryEntry = {
  id: "thread-strip",
  title: "Thread strip",
  component: ThreadStrip as GalleryEntry["component"],
  variants: [
    {
      name: "Two threads",
      props: {
        threads: [
          {
            id: "1",
            title: "Add a How it works section",
            team: ["product", "designer"],
            needsDidi: true,
          },
          {
            id: "2",
            title: "Dark theme",
            team: ["product", "designer", "developer"],
            needsDidi: false,
          },
        ],
      },
    },
  ],
};
