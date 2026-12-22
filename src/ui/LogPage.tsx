import { useState } from "react";
import { FilterRow } from "../../components/filter-row/FilterRow.js";
import { LogEntry } from "../../components/log-entry/LogEntry.js";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import type { LogEvent } from "../workspace/types.js";
import "./pages.css";

export type LogPageProps = {
  events: LogEvent[];
  onCopy: (event: LogEvent) => Promise<boolean>;
  onClose: () => void;
};

const FILTERS = [
  { value: "all", label: "All" },
  { value: "problems", label: "Problems" },
  { value: "run", label: "Runs" },
  { value: "github", label: "GitHub" },
  { value: "system", label: "System" },
] as const;

type Filter = (typeof FILTERS)[number]["value"];

function matches({ level, area }: LogEvent, filter: Filter): boolean {
  if (filter === "all") return true;
  return filter === "problems" ? level !== "ok" : area === filter;
}

function timeOf({ at }: LogEvent): string {
  return new Date(at).toLocaleTimeString("en", {
    hour: "numeric",
    minute: "2-digit",
    second: "2-digit",
  });
}

/** Technical events, newest first. */
export function LogPage({ events, onCopy, onClose }: LogPageProps) {
  const [filter, setFilter] = useState<Filter>("all");
  const shown = events.filter((event) => matches(event, filter));
  return (
    <div className="page">
      <PageHeader
        title="Developer log"
        subtitle="Newest first"
        start={{ icon: "back", label: "Back", onClick: onClose }}
      />
      <main className="page-body">
        <FilterRow
          label="Show"
          options={[...FILTERS]}
          value={filter}
          onChange={setFilter}
        />
        {shown.length === 0 ? (
          <div className="page-empty">
            <h2>Nothing here</h2>
            <p>Nothing of this kind was logged.</p>
          </div>
        ) : (
          <div className="log-list">
            {shown.map((event) => (
              <LogEntry
                key={event.id}
                event={event}
                time={timeOf(event)}
                onCopy={onCopy}
              />
            ))}
          </div>
        )}
        <p className="page-note">
          Passwords and keys are never written here. The steps inside a run are not kept
          yet, only how it started and ended.
        </p>
      </main>
    </div>
  );
}
