import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { Question, type QuestionProps } from "./Question.js";

function QuestionGalleryPreview(props: QuestionProps) {
  if (props.choices.length === 0) {
    return (
      <div
        className="question-gallery-warning"
        role="note"
        aria-label="Empty state warning"
      >
        <strong>Warning:</strong> 0 choices is not a valid state. A Question always
        has 2 to 4 choices.
      </div>
    );
  }
  return <Question {...props} />;
}

export const questionGallery: GalleryEntry = {
  id: "question",
  title: "Question",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: QuestionGalleryPreview as GalleryEntry["component"],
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
    {
      name: "selected",
      props: {
        index: 3,
        total: 5,
        prompt: "Should the chat pin the plan card at the top of every screen?",
        selectedId: "yes-pinned",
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
      name: "disabled",
      props: {
        index: 3,
        total: 5,
        prompt: "Should the chat pin the plan card at the top of every screen?",
        disabled: true,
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
      name: "loading",
      props: {
        index: 3,
        total: 5,
        prompt: "Should the chat pin the plan card at the top of every screen?",
        loading: true,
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
      name: "empty",
      props: {
        index: 3,
        total: 5,
        prompt: "Should the chat pin the plan card at the top of every screen?",
        choices: [],
      },
    },
  ],
};

