import { useId, useState } from "react";
import { Button } from "../button/Button.js";
import "../tokens.css";
import "./PlanPartEditor.css";

export type PlanPartEditorProps = {
  label: string;
  value: string;
  /** Whether Didi wrote this part, so the Council leaves it alone. */
  editedByHand?: boolean;
  /** Left out once the plan can no longer change. */
  onSave?: (value: string) => void;
};

/** One part of the plan, read in full and edited in place. */
export function PlanPartEditor({
  label,
  value,
  editedByHand = false,
  onSave,
}: PlanPartEditorProps) {
  const [draft, setDraft] = useState<string | null>(null);
  const headingId = useId();

  function save(text: string) {
    onSave?.(text.trim());
    setDraft(null);
  }

  return (
    <section className="plan-part-editor" aria-labelledby={headingId}>
      <div className="plan-part-editor-head">
        <h2 id={headingId} className="plan-part-editor-label">
          {label}
        </h2>
        {onSave !== undefined && draft === null && (
          <Button
            label="Edit"
            accessibleLabel={`Edit ${label}`}
            variant="quiet"
            onClick={() => setDraft(value)}
          />
        )}
      </div>
      {draft === null ? (
        <p className="plan-part-editor-value">
          {value === "" ? "Not decided yet" : value}
        </p>
      ) : (
        <>
          <textarea
            className="plan-part-editor-input"
            aria-labelledby={headingId}
            rows={3}
            autoFocus
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
          />
          <div className="plan-part-editor-actions">
            <Button
              label="Save"
              disabled={draft.trim() === ""}
              onClick={() => save(draft)}
            />
            <Button label="Cancel" variant="quiet" onClick={() => setDraft(null)} />
          </div>
        </>
      )}
      {editedByHand && draft === null && (
        <p className="plan-part-editor-note">
          You wrote this part. The Council leaves it as it is.
        </p>
      )}
    </section>
  );
}
