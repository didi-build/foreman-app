import "./calm-tokens.css";

export type CouncilNotesProps = {
  children: string;
};

/**
 * The Council's notes, labelled "Council's notes, not approved by Didi"
 * (brief section 8).
 */
export function CouncilNotes({ children }: CouncilNotesProps) {
  return (
    <aside className="council-notes" aria-label="Council's notes, not approved by Didi">
      <p className="council-notes-eyebrow">Council's notes, not approved by Didi</p>
      <p className="council-notes-text">{children}</p>
    </aside>
  );
}
