import { Button } from "../button/Button.js";
import { RunningCost } from "../running-cost/RunningCost.js";
import "../tokens.css";
import "./ChatTopBar.css";

export type ChatTopBarProps = {
  title: string;
  backLabel: string;
  /** The chat's running cost in US dollars; left out where there is none to show. */
  costUsd?: number;
  onBack?: () => void;
};

export function ChatTopBar({ title, backLabel, costUsd, onBack }: ChatTopBarProps) {
  return (
    <header className="chat-top-bar">
      <div>
        <Button label={backLabel} variant="quiet" onClick={onBack} />
      </div>
      <h1 className="chat-top-bar-title">{title}</h1>
      {costUsd !== undefined && (
        <div className="chat-top-bar-cost" role="group" aria-label="Cost so far">
          <RunningCost cost={costUsd} />
        </div>
      )}
    </header>
  );
}
