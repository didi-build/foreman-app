// The pages that show instead of the app: signing in, waiting for Foreman, and a part of the app
// that has no real data yet.
import type { ReactNode } from "react";
import { Button, LinkButton } from "../../components/button/Button.js";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import { PersonaAvatar } from "../../components/persona-avatar/PersonaAvatar.js";
import "./pages.css";

function Welcome({ title, children }: { title: string; children?: ReactNode }) {
  return (
    <div className="page">
      <main className="welcome">
        <PersonaAvatar persona="foreman" size="large" />
        <h1>{title}</h1>
        {children}
      </main>
    </div>
  );
}

export type SignInPageProps = { signInUrl: string };

export function SignInPage({ signInUrl }: SignInPageProps) {
  return (
    <Welcome title="Foreman">
      <p>Sign in to see your projects.</p>
      <LinkButton label="Sign in with Google" href={signInUrl} wide />
    </Welcome>
  );
}

export type OpeningPageProps = {
  /** Foreman did not answer. The app keeps trying by itself. */
  unreachable?: boolean;
};

export function OpeningPage({ unreachable = false }: OpeningPageProps) {
  return unreachable ? (
    <Welcome title="Foreman does not answer">
      <p role="alert">Check your connection. The app keeps trying.</p>
    </Welcome>
  ) : (
    <Welcome title="Foreman">
      <p>Opening your projects</p>
    </Welcome>
  );
}

export type NotYetPageProps = {
  title: string;
  text: string;
  onClose: () => void;
};

export function NotYetPage({ title, text, onClose }: NotYetPageProps) {
  return (
    <div className="page">
      <PageHeader
        title={title}
        start={{ icon: "back", label: "Back", onClick: onClose }}
      />
      <main className="page-body">
        <div className="page-empty">
          <h2>Not here yet</h2>
          <p>{text}</p>
        </div>
        <Button label="Back" variant="quiet" onClick={onClose} />
      </main>
    </div>
  );
}
