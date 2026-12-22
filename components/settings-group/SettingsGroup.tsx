import type { ReactNode } from "react";
import { Icon } from "../icon/Icon.js";
import "../tokens.css";
import "./SettingsGroup.css";

export type SettingsGroupProps = { title: string; children?: ReactNode };

/** A titled card of rows. */
export function SettingsGroup({ title, children }: SettingsGroupProps) {
  return (
    <section className="settings-group">
      <h2>{title}</h2>
      <div className="settings-rows">{children}</div>
    </section>
  );
}

type RowText = { label: string; hint?: string };

function Label({ label, hint }: RowText) {
  return (
    <span className="settings-label">
      {label}
      {hint !== undefined && <small>{hint}</small>}
    </span>
  );
}

/** Something Didi can read but not change here. */
export function ValueRow({ value, ...text }: RowText & { value: string }) {
  return (
    <div className="settings-row">
      <Label {...text} />
      <span className="settings-value">{value}</span>
    </div>
  );
}

export type SwitchRowProps = RowText & {
  on: boolean;
  disabled?: boolean;
  onChange?: (on: boolean) => void;
};

export function SwitchRow({ on, disabled = false, onChange, ...text }: SwitchRowProps) {
  return (
    <div className="settings-row">
      <Label {...text} />
      <button
        type="button"
        role="switch"
        className="settings-switch"
        aria-checked={on}
        aria-label={text.label}
        disabled={disabled}
        onClick={() => onChange?.(!on)}
      />
    </div>
  );
}

export type SelectRowProps<Value extends string | number> = RowText & {
  options: { value: Value; label: string }[];
  /** `null` when nothing is chosen. */
  value: NoInfer<Value> | null;
  disabled?: boolean;
  onChange?: (value: Value) => void;
};

export function SelectRow<Value extends string | number>({
  options,
  value,
  disabled = false,
  onChange,
  ...text
}: SelectRowProps<Value>) {
  function choose(chosen: string) {
    const option = options.find((each) => String(each.value) === chosen);
    if (option) onChange?.(option.value);
  }
  return (
    <div className="settings-row">
      <Label {...text} />
      <select
        aria-label={text.label}
        value={value ?? ""}
        disabled={disabled}
        onChange={(event) => choose(event.target.value)}
      >
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </div>
  );
}

/** Opens another page. */
export function LinkRow({ onOpen, ...text }: RowText & { onOpen?: () => void }) {
  return (
    <button type="button" className="settings-row" onClick={onOpen}>
      <Label {...text} />
      <Icon name="forward" />
    </button>
  );
}
