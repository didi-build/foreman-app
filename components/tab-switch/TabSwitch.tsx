import { CountBadge } from "../count-badge/CountBadge.js";
import "../tokens.css";
import "./TabSwitch.css";

export type SwitchOption<Value extends string> = {
  value: Value;
  label: string;
  count?: number;
};

export type TabSwitchProps<Value extends string> = {
  label: string;
  options: SwitchOption<Value>[];
  value: Value;
  onChange?: (value: Value) => void;
};

/** A few views of the same thing, one shown at a time. */
export function TabSwitch<Value extends string>({
  label,
  options,
  value,
  onChange,
}: TabSwitchProps<Value>) {
  return (
    <div className="tab-switch" role="group" aria-label={label}>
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
