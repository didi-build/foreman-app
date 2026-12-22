import "../tokens.css";
import "./ChoiceList.css";

export type ChoiceListProps = {
  options: string[];
  /** The index of the option the persona would pick. */
  recommended?: number;
  onChoose?: (option: string) => void;
};

/** Answers to tap under a question. Didi can always write one instead. */
export function ChoiceList({ options, recommended, onChoose }: ChoiceListProps) {
  return (
    <div className="choice-list">
      {options.map((option, index) => (
        <button
          key={option}
          type="button"
          className={`choice${index === recommended ? " choice--recommended" : ""}`}
          aria-description={index === recommended ? "Recommended" : undefined}
          onClick={() => onChoose?.(option)}
        >
          {option}
        </button>
      ))}
    </div>
  );
}
