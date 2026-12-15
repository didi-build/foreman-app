import "./calm-tokens.css";

export type DidiBubbleProps = {
  children: string;
  state?: "sent" | "draft";
};

/**
 * Didi's own message, labelled "Didi". Sent state is the green bubble; draft state
 * is the green muted with "Draft, waiting to send" below (brief section 8).
 */
export function DidiBubble({ children, state = "sent" }: DidiBubbleProps) {
  return (
    <div className="didi-row">
      <div
        className={`didi-bubble didi-bubble--${state}`}
        aria-label={state === "draft" ? "Draft, waiting to send" : "Didi"}
      >
        {children}
      </div>
      {state === "draft" && (
        <p className="didi-draft-caption">Draft, waiting to send</p>
      )}
    </div>
  );
}
