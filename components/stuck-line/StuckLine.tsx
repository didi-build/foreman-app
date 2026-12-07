import "./StuckLine.css";

export type StuckLineVariant = "needs-didi";

export type StuckLineProps = {
  variant: StuckLineVariant;
  href: string;
  label: string;
  when?: string;
  disabled?: boolean;
  offline?: boolean;
};

export function StuckLine({
  variant,
  href,
  label,
  when = "needs Didi",
  disabled = false,
  offline = false,
}: StuckLineProps) {
  const classes = ["stuck-line"];
  classes.push(`stuck-line--${variant}`);
  if (disabled) classes.push("stuck-line--disabled");
  if (offline) classes.push("stuck-line--offline");

  return (
    <li
      className={classes.join(" ")}
      data-component="stuck-line"
      data-variant={variant}
    >
      <span className="stuck-line__dot" aria-hidden="true">
        ·
      </span>
      {offline ? (
        <span className="stuck-line__label stuck-line__label--offline">{label}</span>
      ) : (
        <a
          className="stuck-line__link"
          href={href}
          aria-disabled={disabled}
          tabIndex={disabled ? -1 : undefined}
        >
          {label}
        </a>
      )}
      <span className="stuck-line__when">{when}</span>
    </li>
  );
}
