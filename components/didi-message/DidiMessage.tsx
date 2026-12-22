import "../tokens.css";
import "./DidiMessage.css";

export type DidiMessageProps = {
  text: string;
};

/** Didi's own message. Its side and colour say whose it is; a screen reader hears the name. */
export function DidiMessage({ text }: DidiMessageProps) {
  return (
    <div className="didi-message" role="group" aria-label="Didi">
      <p className="didi-message-text">{text}</p>
    </div>
  );
}
