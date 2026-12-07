import "./SummaryMarker.css";

export type SummaryMarkerVariant = "line";

export type SummaryMarkerProps = {
  variant: SummaryMarkerVariant;
  count: number;
};

export function SummaryMarker({ variant, count }: SummaryMarkerProps) {
  if (count <= 0) {
    return (
      <div
        className="summary-marker summary-marker--empty"
        data-component="summary-marker"
        data-variant={variant}
        hidden
      />
    );
  }
  return (
    <div
      className="summary-marker"
      role="separator"
      aria-label={`Summarized ${count} earlier messages`}
      data-component="summary-marker"
      data-variant={variant}
    >
      <span className="summary-marker__label">Summarized {count} earlier messages</span>
    </div>
  );
}
