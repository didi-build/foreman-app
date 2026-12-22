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

export type LinkButtonProps = Pick<ButtonProps, "label" | "variant" | "wide"> & {
  href: string;
  /** Opens beside the app, for a page outside it. */
  newTab?: boolean;
};

const classes = (variant: ButtonProps["variant"], wide: boolean) =>
  `button button--${variant}${wide ? " button--wide" : ""}`;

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
      className={classes(variant, wide)}
      aria-label={accessibleLabel}
      disabled={disabled}
      onClick={onClick}
    >
      {label}
    </button>
  );
}

/** A button that goes to another page. */
export function LinkButton({
  label,
  href,
  variant = "primary",
  wide = false,
  newTab = false,
}: LinkButtonProps) {
  return (
    <a
      className={classes(variant, wide)}
      href={href}
      {...(newTab ? { target: "_blank", rel: "noreferrer" } : {})}
    >
      {label}
    </a>
  );
}
