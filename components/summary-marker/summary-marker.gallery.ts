import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { SummaryMarker } from "./SummaryMarker.js";

export const summaryMarkerGallery: GalleryEntry = {
  id: "summary-marker",
  title: "SummaryMarker",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: SummaryMarker as GalleryEntry["component"],
  variants: [
    {
      name: "line",
      props: {
        variant: "line",
        count: 12,
      },
    },
    {
      name: "empty",
      props: {
        variant: "line",
        count: 0,
      },
    },
  ],
};
