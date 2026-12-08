import type { ReactNode } from "react";
import "./MessageBubble.css";

export type MessageBubbleVariant = "council" | "didi" | "didi-draft";

export type MessageBubbleProps = {
  variant: MessageBubbleVariant;
  paragraphs: string[];
  draftMarkerText?: string;
  children?: ReactNode;
};

export function MessageBubble({
  variant,
  paragraphs,
  draftMarkerText = "Draft, waiting to send",
  children,
}: MessageBubbleProps) {
  const hasParagraphs = paragraphs.length > 0;
  const content = (
    <>
      {variant !== "council" ? <span className="message-bubble__who">Didi</span> : null}
      {paragraphs.map((text, index) => (
        <p key={index} className="message-bubble__paragraph">
          {text}
        </p>
      ))}
      {children}
    </>
  );

  if (variant === "didi-draft") {
    if (!hasParagraphs && draftMarkerText === "") {
      return null;
    }
    if (!hasParagraphs) {
      return (
        <div
          className="message-bubble__draft-wrap"
          data-component="message-bubble"
          data-variant={variant}
        >
          <small className="message-bubble__draft-marker">{draftMarkerText}</small>
        </div>
      );
    }
    return (
      <div
        className="message-bubble__draft-wrap"
        data-component="message-bubble"
        data-variant={variant}
      >
        <article className="message-bubble message-bubble--didi-draft">
          {content}
        </article>
        <small className="message-bubble__draft-marker">{draftMarkerText}</small>
      </div>
    );
  }

  if (!hasParagraphs) {
    return null;
  }

  const className =
    variant === "council"
      ? "message-bubble message-bubble--council"
      : "message-bubble message-bubble--didi";

  return (
    <article
      className={className}
      data-component="message-bubble"
      data-variant={variant}
    >
      {content}
    </article>
  );
}
