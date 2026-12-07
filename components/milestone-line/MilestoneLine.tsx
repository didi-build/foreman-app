import "./MilestoneLine.css";

export type MilestoneLineVariant = "completed" | "running";

export type MilestoneLineProps = {
  variant: MilestoneLineVariant;
  label: string;
  when?: string;
  disabled?: boolean;
  offline?: boolean;
};

export function MilestoneLine({
  variant,
  label,
  when = "",
  disabled = false,
  offline = false,
}: MilestoneLineProps) {
  const classes = ["milestone-line"];
  classes.push(`milestone-line--${variant}`);
  if (disabled) classes.push("milestone-line--disabled");
  if (offline) classes.push("milestone-line--offline");

  return (
    <li
      className={classes.join(" ")}
      data-component="milestone-line"
      data-variant={variant}
    >
      <span className="milestone-line__tick" aria-hidden="true">
        ✓
      </span>
      <span className="milestone-line__label">{label}</span>
      {when !== "" ? <span className="milestone-line__when">{when}</span> : null}
      {offline ? <span className="milestone-line__offline-note">Offline</span> : null}
    </li>
  );
}
