import "../tokens.css";
import "./Button.css";

export type ButtonProps = {
  label: string;
  /** What a screen reader says when the label alone is not enough, such as "Edit the title". */
  accessibleLabel?: string;
  /** `primary` is the screen's one main action. */
  variant?: "primary" | "quiet";
  type?: "button" | "submit";
  wide?: boolean;
  disabled?: boolean;
  onClick?: () => void;
};

export function Button({
  label,
  accessibleLabel,
  variant = "primary",
  type = "button",
  wide = false,
  disabled = false,
  onClick,
}: ButtonProps) {
  return (
    <button
      type={type}
      className={`button button--${variant}${wide ? " button--wide" : ""}`}
      aria-label={accessibleLabel}
      disabled={disabled}
      onClick={onClick}
    >
      {label}
    </button>
  );
}
