import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { StuckLine } from "./StuckLine.js";

export const stuckLineGallery: GalleryEntry = {
  id: "stuck-line",
  title: "StuckLine",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: StuckLine as GalleryEntry["component"],
  variants: [
    {
      name: "needs-didi",
      props: {
        variant: "needs-didi",
        href: "#item/1234",
        label: "Review the changelog edits",
        when: "needs Didi",
      },
    },
    {
      name: "disabled",
      props: {
        variant: "needs-didi",
        href: "#item/1234",
        label: "Review the changelog edits",
        when: "needs Didi",
        disabled: true,
      },
    },
    {
      name: "offline",
      props: {
        variant: "needs-didi",
        href: "#item/1234",
        label: "Review the changelog edits",
        when: "needs Didi",
        offline: true,
      },
    },
  ],
};
