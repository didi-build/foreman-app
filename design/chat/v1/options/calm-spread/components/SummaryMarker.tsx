import "./calm-tokens.css";

export type SummaryMarkerProps = {
  summary: string;
};

/**
 * A marker shows where an old part of a long chat was summarized
 * (brief section 8).
 */
export function SummaryMarker({ summary }: SummaryMarkerProps) {
  return (
    <aside className="summary-marker" aria-label="Earlier in this chat">
      <p className="summary-marker-eyebrow">Earlier in this chat</p>
      <p className="summary-marker-text">{summary}</p>
    </aside>
  );
}
