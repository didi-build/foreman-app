import type { ScreenEntry } from "../../gallery/lib/types.js";
import { SignInPage, type SignInPageProps } from "../../src/ui/StatusPages.js";

export const screen: ScreenEntry<SignInPageProps> = {
  id: "sign-in/sign-in",
  title: "Sign in",
  component: SignInPage,
  props: { signInUrl: "#sign-in" },
};
