import "./Question.css";

export type QuestionChoice = {
  id: string;
  label: string;
  recommended?: boolean;
};

export type QuestionProps = {
  index: number;
  total: number;
  prompt: string;
  choices: QuestionChoice[];
  selectedId?: string;
  loading?: boolean;
  disabled?: boolean;
  onChoose?: (id: string) => void;
  onAnswerOwn?: () => void;
};

export function Question({
  index,
  total,
  prompt,
  choices,
  selectedId,
  loading = false,
  disabled = false,
  onChoose,
  onAnswerOwn,
}: QuestionProps) {
  const classes = ["question"];
  if (loading) classes.push("question--loading");

  return (
    <section
      className={classes.join(" ")}
      aria-label="Question"
      data-component="question"
      data-variant="with-recommendation"
    >
      <h3 className="question__index">
        Question {index} of {total}
      </h3>
      <p className="question__prompt">{prompt}</p>
      <ol className="question__choices">
        {choices.map((choice) => {
          const isRecommended = choice.recommended === true;
          const isSelected = selectedId === choice.id;
          const classNames = ["question__choice"];
          if (isRecommended) classNames.push("question__choice--recommended");
          if (isSelected) classNames.push("question__choice--selected");

          return (
            <li key={choice.id}>
              <button
                type="button"
                className={classNames.join(" ")}
                onClick={() => onChoose?.(choice.id)}
                disabled={disabled}
                aria-label={
                  isRecommended ? `${choice.label}, recommended` : choice.label
                }
              >
                {isRecommended ? (
                  <span className="question__choice-recommended-label">
                    Recommended
                  </span>
                ) : null}
                <span className="question__choice-row">
                  <span className="question__choice-marker" aria-hidden="true" />
                  <span className="question__choice-label">{choice.label}</span>
                </span>
              </button>
            </li>
          );
        })}
      </ol>
      <a
        className="question__answer-own"
        href="#"
        onClick={(event) => {
          event.preventDefault();
          onAnswerOwn?.();
        }}
      >
        Answer in my own words
      </a>
    </section>
  );
}
