import type { ScreenEntry } from "../../gallery/lib/types.js";
import { OpeningPage, type OpeningPageProps } from "../../src/ui/StatusPages.js";

export const screen: ScreenEntry<OpeningPageProps> = {
  id: "sign-in/unreachable",
  title: "Foreman does not answer",
  component: OpeningPage,
  props: { unreachable: true },
};
