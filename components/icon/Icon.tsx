import "./Icon.css";

const PATHS = {
  back: "M15 5l-7 7 7 7",
  chevron: "M6 9l6 6 6-6",
  forward: "M9 6l6 6-6 6",
  menu: "M4 7h16M4 12h16M4 17h10",
  send: "M12 19V5M5 12l7-7 7 7",
  settings:
    "M4 7h9M19 7h1M4 17h1M11 17h9M13.4 7a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0-5.2 0M5.4 17a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0-5.2 0",
};

export type IconName = keyof typeof PATHS;

export type IconProps = {
  name: IconName;
  /** Turns a chevron over, for something that is open. */
  flipped?: boolean;
};

/** A line icon in the text's colour. Decorative: the control around it carries the label. */
export function Icon({ name, flipped = false }: IconProps) {
  return (
    <svg
      className={`icon${flipped ? " icon--flipped" : ""}`}
      viewBox="0 0 24 24"
      aria-hidden="true"
    >
      <path d={PATHS[name]} />
    </svg>
  );
}
