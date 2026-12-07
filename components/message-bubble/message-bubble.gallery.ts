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
  ],
};
