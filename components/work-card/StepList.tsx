import { useState } from "react";
import { PERSONA_NAMES, type Persona } from "../../src/workspace/personas.js";
import type { Step, Task } from "../../src/workspace/types.js";
import { stepState } from "../../src/workspace/work.js";
import { Icon } from "../icon/Icon.js";
import { PersonaAvatar } from "../persona-avatar/PersonaAvatar.js";
import "./StepList.css";

const STATE_WORDS = { done: "Done", active: "Now", todo: "Not started" };

function Marker({ state }: { state: Task["state"] }) {
  return (
    <span
      className={`step-marker step-marker--${state}`}
      role="img"
      aria-label={STATE_WORDS[state]}
    >
      {state === "done" && "✓"}
    </span>
  );
}

function TaskRow({ task, persona }: { task: Task; persona: Persona }) {
  const started = task.state !== "todo";
  return (
    <li className={`task task--${task.state}`}>
      <Marker state={task.state} />
      <div>
        {task.text}
        {started && task.note !== undefined && (
          <p className="task-note" data-persona={persona}>
            <PersonaAvatar persona={persona} size="tiny" />
            <span>
              <b>{PERSONA_NAMES[persona]}</b> {task.note}
            </span>
          </p>
        )}
      </div>
    </li>
  );
}

/** The steps of a build. The current one starts open; a tap opens or closes any of them. */
export function StepList({ steps }: { steps: Step[] }) {
  const [toggled, setToggled] = useState<ReadonlySet<number>>(new Set());

  function toggle(index: number) {
    const next = new Set(toggled);
    if (!next.delete(index)) next.add(index);
    setToggled(next);
  }

  return (
    <ol className="step-list" aria-label="Progress">
      {steps.map((step, index) => {
        const state = stepState(step);
        const open = (state === "active") !== toggled.has(index);
        return (
          <li key={`${index} ${step.title}`} className={`step step--${state}`}>
            <Marker state={state} />
            <div className="step-body">
              <button
                type="button"
                className="step-title"
                aria-expanded={open}
                onClick={() => toggle(index)}
              >
                {step.title}
                <Icon name="chevron" flipped={open} />
              </button>
              {open && (
                <ul className="task-list">
                  {step.tasks.map((task) => (
                    <TaskRow key={task.text} task={task} persona={step.persona} />
                  ))}
                </ul>
              )}
            </div>
          </li>
        );
      })}
    </ol>
  );
}
