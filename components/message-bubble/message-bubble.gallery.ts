import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { MessageBubble } from "./MessageBubble.js";

export const messageBubbleGallery: GalleryEntry = {
  id: "message-bubble",
  title: "MessageBubble",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: MessageBubble as GalleryEntry["component"],
  variants: [
    {
      name: "council",
      props: {
        variant: "council",
        paragraphs: [
          "The form-trial onboarding is the bigger lift because it owns the submission flow. Let us start there.",
          "The chat should pick up where the last run left off, not start fresh every time.",
        ],
      },
    },
    {
      name: "didi",
      props: {
        variant: "didi",
        paragraphs: ["Yes. The submission must never double."],
      },
    },
    {
      name: "didi-draft",
      props: {
        variant: "didi-draft",
        paragraphs: ['"Yes, but only on screens that show the plan."'],
      },
    },
    {
      name: "long",
      props: {
        variant: "council",
        paragraphs: [
          "The form-trial onboarding is the bigger lift because it owns the submission flow, the draft storage, the retry loop, and the offline queue that lets the worker drain pending runs the moment the network is back. Let us start there so the rest of the chat can reuse the same draft and retry plumbing instead of carrying its own, and so the offline queue has a single owner instead of three.",
          "The chat should pick up where the last run left off, not start fresh every time. That means the summary marker, the looked-at tags, the milestone line, and the stuck line all read from the same source the worker writes to, so a person scrolling back sees the work in the order it happened and not in a snapshot rebuilt from a different store.",
        ],
      },
    },
    {
      name: "empty-council",
      props: {
        variant: "council",
        paragraphs: [],
      },
    },
    {
      name: "empty-didi",
      props: {
        variant: "didi",
        paragraphs: [],
      },
    },
    {
      name: "empty-didi-draft",
      props: {
        variant: "didi-draft",
        paragraphs: [],
      },
    },
  ],
};
