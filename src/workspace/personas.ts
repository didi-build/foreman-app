// The people in every chat: Foreman, who runs the main chat, and the four personas (ADR 0119).
export type Persona = "foreman" | "product" | "designer" | "developer" | "quality";

export const PERSONA_NAMES: Record<Persona, string> = {
  foreman: "Foreman",
  product: "Product",
  designer: "Designer",
  developer: "Developer",
  quality: "Quality",
};

/** "Product, Designer and Quality". */
export function listNames(personas: Persona[]): string {
  const names = personas.map((persona) => PERSONA_NAMES[persona]);
  return new Intl.ListFormat("en", { type: "conjunction", style: "long" })
    .format(names)
    .replace(", and ", " and ");
}
