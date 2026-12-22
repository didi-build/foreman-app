import "../tokens.css";
import "./CouncilMessage.css";

export type CouncilMessageProps = {
  text: string;
  /** What the Council read before it wrote this, shown as "Looked at" tags. */
  lookedAt?: string[];
};

/** The Council's ordinary message: flat on the page, with no card and no label (brief section 8). */
export function CouncilMessage({ text, lookedAt = [] }: CouncilMessageProps) {
  return (
    <div className="council-message">
      {lookedAt.length > 0 && (
        <ul className="council-message-looked-at">
          {lookedAt.map((source) => (
            <li key={source}>Looked at {source}</li>
          ))}
        </ul>
      )}
      <p className="council-message-text">{text}</p>
    </div>
  );
}
