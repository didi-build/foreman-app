import type { GalleryEntry } from "../../gallery/lib/types.js";
import { HeroBanner } from "./HeroBanner.js";

export const heroBannerGallery: GalleryEntry = {
  id: "hero-banner",
  title: "HeroBanner",
  component: HeroBanner as GalleryEntry["component"],
  variants: [
    { name: "Title only", props: { title: "What are we building?" } },
    {
      name: "With text",
      props: {
        title: "What is the idea?",
        text: "Write it the way you would say it. The Council asks about the rest.",
      },
    },
  ],
};
