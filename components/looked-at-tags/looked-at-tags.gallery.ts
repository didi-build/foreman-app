import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { LookedAtTags } from "./LookedAtTags.js";

export const lookedAtTagsGallery: GalleryEntry = {
  id: "looked-at-tags",
  title: "LookedAtTags",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: LookedAtTags as GalleryEntry["component"],
  variants: [
    {
      name: "list",
      props: {
        variant: "list",
        tags: ["launchpad/forms.py", "launchpad/queue.py", "launchpad/runs.json"],
      },
    },
    {
      name: "tag",
      props: {
        variant: "tag",
        tags: ["launchpad/forms.py"],
      },
    },
    {
      name: "empty",
      props: {
        variant: "list",
        tags: [],
      },
    },
    {
      name: "long",
      props: {
        variant: "list",
        tags: [
          "launchpad/forms.py",
          "launchpad/queue.py",
          "launchpad/runs.json",
          "launchpad/chat/index.ts",
          "launchpad/chat/Question.tsx",
          "launchpad/chat/PlanCard.tsx",
          "launchpad/chat/MessageBubble.tsx",
        ],
      },
    },
  ],
};
