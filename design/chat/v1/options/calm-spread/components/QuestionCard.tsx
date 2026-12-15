import "./calm-tokens.css";

export type Choice = {
  label: string;
  recommended?: boolean;
};

export type QuestionCardProps = {
  prompt: string;
  choices: Choice[];
  lookedAt?: string[];
};

/**
 * The Council asks one question at a time, with 2 to 4 choices to tap and its
 * recommendation marked. The "recommended" label sits inside the choice's box
 * along its top edge above the choice text, so the text keeps the full width
 * (brief section 8).
 */
export function QuestionCard({ prompt, choices, lookedAt }: QuestionCardProps) {
  return (
    <section className="question-card" aria-labelledby="qc-prompt">
      <h2 id="qc-prompt" className="question-card-prompt">
        {prompt}
      </h2>
      <div className="question-card-choices" role="radiogroup" aria-labelledby="qc-prompt">
        {choices.map((choice) => (
          <button
            key={choice.label}
            type="button"
            className={`question-choice${choice.recommended ? " question-choice--recommended" : ""}`}
            aria-checked={choice.recommended ? "true" : "false"}
            role="radio"
          >
            {choice.recommended && <span className="question-choice-flag">Recommended</span>}
            <span className="question-choice-text">{choice.label}</span>
          </button>
        ))}
      </div>
      <button type="button" className="question-card-own-words">
        Answer in my own words
      </button>
      {lookedAt !== undefined && lookedAt.length > 0 && (
        <ul className="question-card-looked" aria-label="Looked at">
          {lookedAt.map((item) => (
            <li key={item} className="looked-tag">
              Looked at: {item}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
