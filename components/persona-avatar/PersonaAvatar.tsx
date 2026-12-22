import type { ReactNode } from "react";
import type { Persona } from "../../src/workspace/personas.js";
import "../tokens.css";
import "./PersonaAvatar.css";

const FACE = "#26190f";

function Eye({ x, y }: { x: number; y: number }) {
  return <circle className="persona-eye" cx={x} cy={y} r={2.6} fill={FACE} />;
}

function Smile({ x, y, width = 4 }: { x: number; y: number; width?: number }) {
  return (
    <path
      d={`M${x - width} ${y}q${width} ${width} ${width * 2} 0`}
      fill="none"
      stroke={FACE}
      strokeWidth={2}
      strokeLinecap="round"
    />
  );
}

/** One body, one face and one accessory each. */
const CHARACTERS: Record<Persona, ReactNode> = {
  foreman: (
    <>
      <path
        d="M8 30C7 18 14 12 24 12s18 6 17 18c-1 11-6 15-17 15S9 41 8 30Z"
        fill="#ffc233"
      />
      <Eye x={18} y={30} />
      <Eye x={30} y={30} />
      <Smile x={24} y={35} />
      <path d="M9 23C9 12 15 5 24 5s15 7 15 18Z" fill="#ff7b2e" />
      <rect x="5" y="20.5" width="38" height="5" rx="2.5" fill="#e4601a" />
      <rect x="21" y="4" width="6" height="15" rx="3" fill="#ffb27f" />
    </>
  ),
  product: (
    <>
      <path
        d="M24 8c6-3 10 1 11 5 6 1 9 6 7 11 3 5 1 11-5 13-2 6-9 7-13 4-5 3-11 1-13-4-6-2-8-8-5-13-2-5 1-10 7-11 1-4 6-8 11-5Z"
        fill="#ff8a5c"
      />
      <Eye x={18} y={25} />
      <Eye x={30} y={25} />
      <Smile x={24} y={30} width={5} />
      <path
        d="M24 9c0-4 2-7 7-8 0 5-3 8-7 8Zm0 0c0-3-2-5-6-6 0 4 2 6 6 6Z"
        fill="#3fae62"
      />
    </>
  ),
  designer: (
    <>
      <path
        d="M24 9c11 0 14 9 16 18 2 11-4 18-9 17-3-1-4-3-7-3s-4 2-7 3c-6 1-11-6-9-17C10 18 13 9 24 9Z"
        fill="#f58bd0"
      />
      <Eye x={18} y={26} />
      <Eye x={30} y={26} />
      <circle cx="14" cy="31" r="2.6" fill="#ff5fae" opacity=".7" />
      <circle cx="34" cy="31" r="2.6" fill="#ff5fae" opacity=".7" />
      <Smile x={24} y={31} width={3} />
      <path d="M8 15C8 7 17 3 27 4c9 1 14 5 13 9-7 4-22 6-32 2Z" fill="#7b3fe4" />
      <path d="M26 5l2-4" stroke="#7b3fe4" strokeWidth="3" strokeLinecap="round" />
    </>
  ),
  developer: (
    <>
      <path
        d="M14 11h20c6 0 8 4 8 10v12c0 8-3 11-10 11H16C9 44 6 41 6 33V21c0-6 2-10 8-10Z"
        fill="#6aa2ff"
      />
      <rect x="11" y="20" width="26" height="13" rx="6.5" fill="#fff" />
      <Eye x={18} y={26.5} />
      <Eye x={30} y={26.5} />
      <Smile x={24} y={37} width={3} />
      <path
        d="M6 25C5 9 14 4 24 4s19 5 18 21"
        fill="none"
        stroke="#22409a"
        strokeWidth="3.4"
      />
      <rect x="2" y="20" width="7" height="13" rx="3.5" fill="#22409a" />
      <rect x="39" y="20" width="7" height="13" rx="3.5" fill="#22409a" />
    </>
  ),
  quality: (
    <>
      <path
        d="M24 4c5 0 7 6 11 13 4 8 8 13 5 20-2 5-8 8-16 8S10 42 8 37c-3-7 1-12 5-20C17 10 19 4 24 4Z"
        fill="#4fcf86"
      />
      <circle cx="17" cy="26" r="6.6" fill="#fff" stroke="#0f5a33" strokeWidth="2.4" />
      <circle cx="31" cy="26" r="6.6" fill="#fff" stroke="#0f5a33" strokeWidth="2.4" />
      <Eye x={17.6} y={26} />
      <Eye x={30.4} y={26} />
      <path d="M20 37h8" stroke="#26190f" strokeWidth="2" strokeLinecap="round" />
    </>
  ),
};

export type PersonaAvatarProps = {
  persona: Persona;
  size?: "tiny" | "small" | "medium" | "large";
  /** Moves faster while the persona is working. */
  busy?: boolean;
};

/** A persona's character. Decorative: the persona's name is always in the text beside it. */
export function PersonaAvatar({
  persona,
  size = "medium",
  busy = false,
}: PersonaAvatarProps) {
  return (
    <svg
      className={`persona-avatar persona-avatar--${size}${busy ? " persona-avatar--busy" : ""}`}
      viewBox="0 0 48 48"
      aria-hidden="true"
    >
      <g className="persona-body">{CHARACTERS[persona]}</g>
    </svg>
  );
}

export type PersonaStackProps = {
  personas: Persona[];
  size?: PersonaAvatarProps["size"];
};

/** The characters of everyone in a thread, overlapping. */
export function PersonaStack({ personas, size = "small" }: PersonaStackProps) {
  return (
    <span className="persona-stack">
      {personas.map((persona) => (
        <PersonaAvatar key={persona} persona={persona} size={size} />
      ))}
    </span>
  );
}
