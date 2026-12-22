import type { GalleryEntry } from "../../gallery/lib/types.js";
import type { LogEvent } from "../../src/workspace/types.js";
import { LogEntry } from "./LogEntry.js";

const event: LogEvent = {
  id: "1",
  at: "2026-06-17T09:22:00Z",
  area: "run",
  level: "error",
  text: "developer run stopped: out of turns",
  details: { item: "Dark theme", turns: "100 of 100" },
};

export const logEntryGallery: GalleryEntry = {
  id: "log-entry",
  title: "Log entry",
  component: LogEntry as GalleryEntry["component"],
  variants: [
    { name: "Closed", props: { event, time: "9:22:00 AM" } },
    { name: "Open", props: { event, time: "9:22:00 AM", startsOpen: true } },
  ],
};
