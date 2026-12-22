import { ChatTopBar } from "../../../components/chat-top-bar/ChatTopBar.js";
import { PlanPartEditor } from "../../../components/plan-part-editor/PlanPartEditor.js";
import "../../../components/tokens.css";
import type { PlanDraft, PlanEdit } from "../types.js";
import "./chat.css";

export type PlanScreenProps = {
  plan: PlanDraft;
  /** A submitted plan is read only. */
  editable: boolean;
  error?: string;
  onEdit: (edit: PlanEdit) => void;
  onClose: () => void;
};

const TEXT_PARTS = [
  { part: "title", label: "Title" },
  { part: "plan", label: "Plan" },
  { part: "direction", label: "Direction" },
] as const;

/** The plan card opened full screen, with each part editable. */
export function PlanScreen({
  plan,
  editable,
  error,
  onEdit,
  onClose,
}: PlanScreenProps) {
  return (
    <div className="chat-page">
      <div className="chat-page-top">
        <ChatTopBar title="Plan" backLabel="Close" onBack={onClose} />
      </div>
      <main className="chat-page-body">
        {error !== undefined && (
          <p className="chat-page-error" role="alert">
            {error}
          </p>
        )}
        <div className="plan-parts">
          {TEXT_PARTS.map(({ part, label }) => (
            <PlanPartEditor
              key={part}
              label={label}
              value={plan[part]}
              editedByHand={plan.editedByHand.includes(part)}
              onSave={editable ? (value) => onEdit({ part, value }) : undefined}
            />
          ))}
          <fieldset className="needs-didi" disabled={!editable}>
            <legend>Needs Didi</legend>
            {[
              { value: true, label: "Yes, ask me before it is built" },
              { value: false, label: "No, go ahead when the checks pass" },
            ].map(({ value, label }) => (
              <label key={label}>
                <input
                  type="radio"
                  name="needs-didi"
                  checked={plan.needsDidi === value}
                  onChange={() => onEdit({ part: "needsDidi", value })}
                />
                {label}
              </label>
            ))}
          </fieldset>
        </div>
      </main>
    </div>
  );
}
