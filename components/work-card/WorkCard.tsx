import { useLayoutEffect, useRef, useState } from "react";
import { PERSONA_NAMES } from "../../src/workspace/personas.js";
import type { Request, Work } from "../../src/workspace/types.js";
import { statusOf } from "../../src/workspace/work.js";
import { Button, LinkButton } from "../button/Button.js";
import { DesignOptions } from "../design-options/DesignOptions.js";
import { Icon } from "../icon/Icon.js";
import { PersonaAvatar, PersonaStack } from "../persona-avatar/PersonaAvatar.js";
import "../tokens.css";
import { StepList } from "./StepList.js";
import "./WorkCard.css";

export type WorkCardProps = {
  work: Work;
  projectName: string;
  paused?: boolean;
  startsOpen?: boolean;
  /** In the work's own thread there is no button to open that thread. */
  inOwnThread?: boolean;
  onBuild?: () => void;
  onChange?: () => void;
  onPickDesign?: (option: string) => void;
  onOpenThread?: () => void;
};

function Settled({ settled }: Pick<Work, "settled">) {
  if (settled.length === 0) {
    return (
      <p className="work-card-quiet">Nothing settled yet. It fills in as you answer.</p>
    );
  }
  return (
    <section className="work-card-section">
      <h3>What we settled</h3>
      <ul>
        {settled.map(({ persona, text }, index) => (
          <li key={index}>
            <PersonaAvatar persona={persona} size="small" />
            <span>
              <span className="visually-hidden">{PERSONA_NAMES[persona]}: </span>
              {text}
            </span>
          </li>
        ))}
      </ul>
    </section>
  );
}

/** What Foreman asks Didi, and where to answer it until the app can. */
function Requests({
  requests,
  answerPage,
}: {
  requests: Request[];
  answerPage: string;
}) {
  return (
    <section className="work-card-section work-card-requests">
      <h3>Needs you</h3>
      <ul>
        {requests.map(({ id, persona, text }) => (
          <li key={id}>
            <PersonaAvatar persona={persona} size="small" />
            <span>{text}</span>
          </li>
        ))}
      </ul>
      <LinkButton label="Answer in Windmill" href={answerPage} wide newTab />
    </section>
  );
}

/**
 * One piece of work, the same card in the main chat, in its thread and on the dashboard. A tap
 * opens it in place, with what was settled, the steps and the notes the personas left.
 */
export function WorkCard({
  work,
  projectName,
  paused = false,
  startsOpen = false,
  inOwnThread = false,
  onBuild,
  onChange,
  onPickDesign,
  onOpenThread,
}: WorkCardProps) {
  const [open, setOpen] = useState(startsOpen);
  const card = useRef<HTMLElement>(null);
  const status = statusOf(work, paused);
  const { need } = work;

  function toggle() {
    setOpen(!open);
  }

  // Bring what just opened into view. The first render is not a tap, so it does not scroll.
  const wasOpen = useRef(open);
  useLayoutEffect(() => {
    if (open && !wasOpen.current) {
      card.current?.scrollIntoView({ block: "nearest", behavior: "smooth" });
    }
    wasOpen.current = open;
  }, [open]);

  return (
    <article ref={card} className="work-card" data-persona={status.persona}>
      <button
        type="button"
        className="work-card-head"
        aria-expanded={open}
        onClick={toggle}
      >
        <span className="work-card-top">
          {!inOwnThread && <PersonaStack personas={work.team} />}
          <span className="work-card-project">{projectName}</span>
          <span>{status.phase}</span>
        </span>
        <span className="work-card-title">
          {work.title}
          <Icon name="chevron" flipped={open} />
        </span>
        {status.progress !== null && (
          <span className="work-card-bar">
            <i style={{ width: `${status.progress * 100}%` }} />
          </span>
        )}
        <span className="work-card-now">
          <PersonaAvatar persona={status.persona} size="small" busy={status.active} />
          {status.text}
        </span>
      </button>
      {open && (
        <div className="work-card-details">
          {(work.settled.length > 0 || work.working === undefined) && (
            <Settled settled={work.settled} />
          )}
          {work.steps.length > 0 && (
            <section className="work-card-section">
              <h3>Progress</h3>
              <StepList steps={work.steps} />
            </section>
          )}
        </div>
      )}
      {need?.kind === "design-pick" && (
        <DesignOptions options={need.options} onPick={onPickDesign} />
      )}
      {need?.kind === "requests" && <Requests {...need} />}
      {need?.kind === "approval" && (
        <div className="work-card-actions">
          <Button label="Build it" wide onClick={onBuild} />
          <Button label="Change" variant="quiet" onClick={onChange} />
        </div>
      )}
      {!inOwnThread && need?.kind === "question" && (
        <Button label="Answer in the thread" wide onClick={onOpenThread} />
      )}
      {!inOwnThread && open && need?.kind !== "question" && (
        <Button label="Open the thread" variant="quiet" wide onClick={onOpenThread} />
      )}
    </article>
  );
}
