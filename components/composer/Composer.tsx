import { useState, type FormEvent, type Ref } from "react";
import { Button } from "../button/Button.js";
import "../tokens.css";
import "./Composer.css";

export type ComposerProps = {
  placeholder: string;
  /** While true the text can still be written, but not sent. */
  sendingPaused?: boolean;
  /** Lets a screen move focus here, for "Answer in my own words". */
  inputRef?: Ref<HTMLTextAreaElement>;
  onSend?: (text: string) => void;
};

export function Composer({
  placeholder,
  sendingPaused = false,
  inputRef,
  onSend,
}: ComposerProps) {
  const [text, setText] = useState("");
  const message = text.trim();

  function send(event: FormEvent) {
    event.preventDefault();
    if (message === "" || sendingPaused) return;
    onSend?.(message);
    setText("");
  }

  return (
    <form className="composer" onSubmit={send}>
      <textarea
        ref={inputRef}
        className="composer-input"
        aria-label="Message to the Council"
        placeholder={placeholder}
        rows={1}
        value={text}
        onChange={(event) => setText(event.target.value)}
      />
      <Button label="Send" type="submit" disabled={message === "" || sendingPaused} />
    </form>
  );
}
