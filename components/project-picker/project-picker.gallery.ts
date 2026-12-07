import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { ProjectPicker } from "./ProjectPicker.js";

export const projectPickerGallery: GalleryEntry = {
  id: "project-picker",
  title: "ProjectPicker",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: ProjectPicker as GalleryEntry["component"],
  variants: [
    {
      name: "compact",
      props: {
        variant: "compact",
        project: "launchpad",
        href: "#projects",
      },
    },
    {
      name: "loading",
      props: {
        variant: "compact",
        project: "launchpad",
        loading: true,
      },
    },
    {
      name: "empty",
      props: {
        variant: "compact",
        project: "",
      },
    },
    {
      name: "offline",
      props: {
        variant: "compact",
        project: "launchpad",
        offline: true,
      },
    },
    {
      name: "long",
      props: {
        variant: "compact",
        project:
          "foreman-launchpad-internal-pwa-bundle-and-gallery-with-staging-frontend",
      },
    },
  ],
};
