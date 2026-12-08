import specMarkdown from "../../design/gallery/chat/spec.md?raw";
import type { GalleryEntry } from "../../gallery/lib/types.js";
import { PlanCard } from "./PlanCard.js";

export const planCardGallery: GalleryEntry = {
  id: "plan-card",
  title: "PlanCard",
  specPath: "design/gallery/chat/spec.md",
  specMarkdown,
  component: PlanCard as GalleryEntry["component"],
  variants: [
    {
      name: "compact",
      props: {
        variant: "compact",
        title: "Ship the chat on the phone",
        plan: "Council shapes the plan with Didi, one question at a time.",
        direction: "Mobile first. One column at 375px.",
        needsDidi: false,
        keptParts: ["Mobile first. One column at 375px."],
        state: "draft",
      },
    },
    {
      name: "full",
      props: {
        variant: "full",
        title: "Ship the chat on the phone",
        plan: "Council shapes the plan with Didi, one question at a time, and pins the plan card at the top.",
        direction: "Mobile first. One column at 375px.",
        needsDidi: true,
        keptParts: ["Mobile first."],
        state: "draft",
      },
    },
    {
      name: "submitted",
      props: {
        variant: "compact",
        title: "Ship the chat on the phone",
        plan: "Council shapes the plan with Didi, one question at a time.",
        direction: "Mobile first. One column at 375px.",
        needsDidi: false,
        state: "submitted",
      },
    },
    {
      name: "loading",
      props: {
        variant: "full",
        title: "Ship the chat on the phone",
        plan: "Council shapes the plan with Didi, one question at a time.",
        direction: "Mobile first. One column at 375px.",
        needsDidi: false,
        state: "draft",
        loading: true,
      },
    },
    {
      name: "long",
      props: {
        variant: "full",
        title: "Ship the chat on the phone with offline drafts and a running cost line",
        plan: "Council shapes the plan with Didi, one question at a time, and pins the plan card at the top of every chat screen so the work and the plan stay close. The draft stays on the device until the network is back, and the running cost shows how much the chat has used so far.",
        direction:
          "Mobile first, one column at 375 px, with the same warm off-white surface as the rest of the app, and the same green accent for the parts Didi shaped by hand.",
        needsDidi: true,
        keptParts: ["Mobile first, one column at 375 px,"],
        state: "draft",
      },
    },
    {
      name: "edit",
      props: {
        variant: "full",
        title: "Ship the chat on the phone",
        plan: "Council shapes the plan with Didi, one question at a time.",
        direction: "Mobile first. One column at 375px.",
        needsDidi: false,
        state: "draft",
      },
    },
  ],
};
