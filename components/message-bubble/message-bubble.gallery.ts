import type { GalleryEntry } from "../../gallery/lib/types.js";
import { MessageBubble } from "./MessageBubble.js";

export const messageBubbleGallery: GalleryEntry = {
  id: "message-bubble",
  title: "Message bubble",
  component: MessageBubble as GalleryEntry["component"],
  variants: [
    { name: "Yours", props: { from: "didi", text: "Can we show how the form works?" } },
    {
      name: "Product",
      props: { from: "product", text: "Yes. Three short steps should do it." },
    },
    { name: "Designer", props: { from: "designer", text: "Two versions are ready." } },
    {
      name: "Developer",
      props: { from: "developer", text: "A small slice is quick to build." },
    },
    {
      name: "Quality",
      props: { from: "quality", text: "Nothing was lost, so it passes." },
    },
    { name: "Typing", props: { from: "foreman", typing: true } },
  ],
};
