import type { GalleryEntry } from "../../gallery/lib/types.js";
import { PersonaAvatar } from "./PersonaAvatar.js";

export const personaAvatarGallery: GalleryEntry = {
  id: "persona-avatar",
  title: "Persona avatar",
  component: PersonaAvatar as GalleryEntry["component"],
  variants: [
    { name: "Foreman", props: { persona: "foreman", size: "large" } },
    { name: "Product", props: { persona: "product", size: "large" } },
    { name: "Designer", props: { persona: "designer", size: "large" } },
    { name: "Developer", props: { persona: "developer", size: "large" } },
    { name: "Quality", props: { persona: "quality", size: "large" } },
  ],
};
