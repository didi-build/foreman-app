import "../tokens.css";
import "./SuggestionPills.css";

export type Pill = { label: string; accessibleLabel?: string };

export type SuggestionPillsProps<Item extends Pill> = {
  pills: Item[];
  onTap?: (pill: Item) => void;
};

/** What Didi may want to say or do next, as pills that float over the end of the chat. */
export function SuggestionPills<Item extends Pill>({
  pills,
  onTap,
}: SuggestionPillsProps<Item>) {
  return (
    <div className="suggestion-pills" role="group" aria-label="Suggestions">
      {pills.map((pill) => (
        <button
          key={pill.label}
          type="button"
          aria-label={pill.accessibleLabel}
          onClick={() => onTap?.(pill)}
        >
          {pill.label}
        </button>
      ))}
    </div>
  );
}
