import type { FormEvent, KeyboardEvent, Ref } from "react";
import { Icon } from "../icon/Icon.js";
import "../tokens.css";
import "./Composer.css";

export type ComposerProps = {
  placeholder: string;
  value: string;
  /** Lets a screen move focus here, for "Change" on a plan. */
  inputRef?: Ref<HTMLTextAreaElement>;
  onChange?: (text: string) => void;
  onSend?: (text: string) => void;
};

/** Where Didi writes. Enter sends, Shift and Enter starts a new line. */
export function Composer({
  placeholder,
  value,
  inputRef,
  onChange,
  onSend,
}: ComposerProps) {
  const message = value.trim();

  function send(event: FormEvent) {
    event.preventDefault();
    if (message !== "") onSend?.(message);
  }

  function sendOnEnter(event: KeyboardEvent<HTMLTextAreaElement>) {
    if (event.key === "Enter" && !event.shiftKey && !event.nativeEvent.isComposing) {
      send(event);
    }
  }

  return (
    <form className="composer" onSubmit={send}>
      <textarea
        ref={inputRef}
        aria-label="Message"
        enterKeyHint="send"
        placeholder={placeholder}
        rows={1}
        value={value}
        onChange={(event) => onChange?.(event.target.value)}
        onKeyDown={sendOnEnter}
      />
      <button
        type="submit"
        aria-label="Send"
        disabled={message === ""}
        // Keeps the keyboard open after a tap.
        onPointerDown={(event) => event.preventDefault()}
      >
        <Icon name="send" />
      </button>
    </form>
  );
}
