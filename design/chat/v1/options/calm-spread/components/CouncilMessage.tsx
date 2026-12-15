import "./calm-tokens.css";

export type CouncilMessageProps = {
  children: string;
};

/**
 * A plain message from the Council, sitting flat on the page with no card and no
 * label. Brief section 8: "The Council's ordinary messages sit flat on the page, with
 * no card, no bubble and no 'Council' label."
 */
export function CouncilMessage({ children }: CouncilMessageProps) {
  return <p className="council-message">{children}</p>;
}
