import "../tokens.css";
import "./DidiMessage.css";

export type DidiMessageProps = {
  text: string;
};

export function DidiMessage({ text }: DidiMessageProps) {
  return (
    <div className="didi-message">
      <p className="didi-message-label">Didi</p>
      <p className="didi-message-text">{text}</p>
    </div>
  );
}
