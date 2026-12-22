import { useId } from "react";
import { Button } from "../button/Button.js";
import "../tokens.css";
import "./QuestionCard.css";

export type QuestionChoice = {
  id: string;
  label: string;
  recommended?: boolean;
};

export type QuestionCardProps = {
  prompt: string;
  /** 2 to 4 choices (brief section 8). */
  choices: QuestionChoice[];
  onChoose?: (choice: QuestionChoice) => void;
  onAnswerInOwnWords?: () => void;
};

/** One open question from the Council. */
export function QuestionCard({
  prompt,
  choices,
  onChoose,
  onAnswerInOwnWords,
}: QuestionCardProps) {
  const promptId = useId();
  return (
    <section className="question-card" aria-labelledby={promptId}>
      <h2 id={promptId} className="question-card-prompt">
        {prompt}
      </h2>
      <div className="question-card-choices">
        {choices.map((choice) => (
          <button
            key={choice.id}
            type="button"
            className={`question-card-choice${choice.recommended ? " question-card-choice--recommended" : ""}`}
            onClick={() => onChoose?.(choice)}
          >
            {choice.recommended && (
              <span className="question-card-recommended">Recommended </span>
            )}
            {choice.label}
          </button>
        ))}
      </div>
      <Button
        label="Answer in my own words"
        variant="quiet"
        wide
        onClick={onAnswerInOwnWords}
      />
    </section>
  );
}
