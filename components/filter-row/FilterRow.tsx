import { CountBadge } from "../count-badge/CountBadge.js";
import "../tokens.css";
import "./FilterRow.css";

export type FilterOption<Value extends string> = {
  value: Value;
  label: string;
  count?: number;
};

export type FilterRowProps<Value extends string> = {
  label: string;
  options: FilterOption<Value>[];
  value: Value;
  onChange?: (value: Value) => void;
};

/** One filter in a row that scrolls sideways when it is long. */
export function FilterRow<Value extends string>({
  label,
  options,
  value,
  onChange,
}: FilterRowProps<Value>) {
  return (
    <div className="filter-row" role="group" aria-label={label}>
      {options.map((option) => (
        <button
          key={option.value}
          type="button"
          aria-pressed={option.value === value}
          onClick={() => onChange?.(option.value)}
        >
          {option.label} <CountBadge count={option.count ?? 0} />
        </button>
      ))}
    </div>
  );
}
