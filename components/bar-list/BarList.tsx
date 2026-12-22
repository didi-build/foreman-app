import type { Persona } from "../../src/workspace/personas.js";
import { PersonaAvatar } from "../persona-avatar/PersonaAvatar.js";
import "../tokens.css";
import "./BarList.css";

export type Bar = {
  label: string;
  value: number;
  /** The value as Didi reads it, such as "$1.52". */
  text: string;
  persona?: Persona;
};

export type BarListProps = { bars: Bar[] };

/** Amounts side by side, each bar measured against the largest. */
export function BarList({ bars }: BarListProps) {
  const largest = Math.max(...bars.map(({ value }) => value), 0);
  return (
    <ul className="bar-list">
      {bars.map(({ label, value, text, persona }) => (
        <li key={label}>
          <span className="bar-list-row">
            {persona && <PersonaAvatar persona={persona} size="small" />}
            <span className="bar-list-label">{label}</span>
            <b>{text}</b>
          </span>
          <span className="bar-list-bar">
            <i style={{ width: `${largest === 0 ? 0 : (value / largest) * 100}%` }} />
          </span>
        </li>
      ))}
    </ul>
  );
}
