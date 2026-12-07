import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { Question } from "./Question.js";

export const questionGallery: GalleryEntry = {
  id: "question",
  title: "Question",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: Question as GalleryEntry["component"],
  variants: [
    {
      name: "with-recommendation",
      props: {
        index: 3,
        total: 5,
        prompt: "Should the chat pin the plan card at the top of every screen?",
        choices: [
          {
            id: "yes-pinned",
            label: "Yes, pinned at the top",
            recommended: true,
          },
          { id: "yes-collapsible", label: "Yes, but collapsible" },
          { id: "no-first-screen", label: "No, only on the first screen" },
        ],
      },
    },
    {
      name: "two-choices",
      props: {
        index: 4,
        total: 5,
        prompt: "Should the chat keep its draft on the device when offline?",
        choices: [
          {
            id: "yes-keep",
            label: "Yes, keep the draft on the device",
            recommended: true,
          },
          { id: "no-drop", label: "No, drop it" },
        ],
      },
    },
    {
      name: "four-choices",
      props: {
        index: 1,
        total: 5,
        prompt: "How should the chat open when there is no network?",
        choices: [
          {
            id: "cached-shell",
            label: "Open from the cached shell",
            recommended: true,
          },
          { id: "offline-message", label: "Show an offline message" },
          { id: "placeholder", label: "Show a placeholder screen" },
          { id: "retry", label: "Try the network again" },
        ],
      },
    },
  ],
};
