import "./ProjectPicker.css";

export type ProjectPickerVariant = "compact";

export type ProjectPickerProps = {
  variant: ProjectPickerVariant;
  project: string;
  href?: string;
  loading?: boolean;
  offline?: boolean;
};

export function ProjectPicker({
  variant,
  project,
  href = "#",
  loading = false,
  offline = false,
}: ProjectPickerProps) {
  if (!project) {
    return (
      <span
        className="project-picker project-picker--empty"
        data-component="project-picker"
        data-variant={variant}
        hidden
      />
    );
  }
  if (loading) {
    return (
      <span
        className="project-picker project-picker--loading"
        data-component="project-picker"
        data-variant={variant}
        aria-label="Loading projects"
      >
        Loading project…
      </span>
    );
  }
  return (
    <a
      className={`project-picker${offline ? " project-picker--offline" : ""}`}
      href={href}
      data-component="project-picker"
      data-variant={variant}
      aria-label={`Project: ${project}`}
      aria-disabled={offline}
    >
      <span className="project-picker__dot" aria-hidden="true" />
      <span className="project-picker__name">{project}</span>
      <span className="project-picker__chevron" aria-hidden="true">
        ▾
      </span>
    </a>
  );
}
