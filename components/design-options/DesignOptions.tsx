import "../tokens.css";
import "./DesignOptions.css";

export type DesignOptionsProps = {
  options: string[];
  onPick?: (option: string) => void;
};

/** Two layouts to choose from, each with a small sketch. The sketches are only placeholders. */
export function DesignOptions({ options, onPick }: DesignOptionsProps) {
  return (
    <div className="design-options">
      {options.map((option, index) => (
        <button
          key={option}
          type="button"
          className="design-option"
          onClick={() => onPick?.(option)}
        >
          <span
            className={`design-sketch${index % 2 === 1 ? " design-sketch--roomy" : ""}`}
            aria-hidden="true"
          >
            <i />
            <i />
            <i />
            <i />
          </span>
          {option}
        </button>
      ))}
    </div>
  );
}
