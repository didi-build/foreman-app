import "../tokens.css";
import "./HeroBanner.css";

export type HeroBannerProps = {
  title: string;
  text?: string;
};

/** The opening of a screen with nothing on it yet: a title under three friendly shapes. */
export function HeroBanner({ title, text }: HeroBannerProps) {
  return (
    <div className="hero-banner">
      <svg
        className="hero-banner-shapes"
        viewBox="0 0 340 112"
        preserveAspectRatio="xMidYMax slice"
        aria-hidden="true"
      >
        <circle cx="70" cy="80" r="52" fill="var(--tile-choice-alt)" />
        <rect x="120" y="22" width="90" height="100" rx="18" fill="var(--tile-plan)" />
        <path d="M205 112a58 58 0 0 1 116 0z" fill="var(--tile-good)" />
        <g fill="var(--ink)">
          <circle cx="55" cy="68" r="5" />
          <circle cx="85" cy="68" r="5" />
          <circle cx="150" cy="60" r="5" />
          <circle cx="180" cy="60" r="5" />
          <circle cx="250" cy="90" r="5" />
          <circle cx="276" cy="90" r="5" />
        </g>
        <path
          d="M58 82q12 12 24 0M154 74q11 11 22 0"
          fill="none"
          stroke="var(--ink)"
          strokeWidth="4"
          strokeLinecap="round"
        />
      </svg>
      <div className="hero-banner-words">
        <h1 className="hero-banner-title">{title}</h1>
        {text !== undefined && <p className="hero-banner-text">{text}</p>}
      </div>
    </div>
  );
}
