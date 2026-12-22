import type { GalleryEntry } from "../../gallery/lib/types.js";
import { createSampleWorkspace } from "../../src/workspace/sample/sample-data.js";
import { WorkCard } from "./WorkCard.js";

const [designPick, building, , done] = createSampleWorkspace(
  new Date("2026-06-17T09:41:00Z"),
).works;

export const workCardGallery: GalleryEntry = {
  id: "work-card",
  title: "Work card",
  component: WorkCard as GalleryEntry["component"],
  variants: [
    {
      name: "Waiting for a design pick",
      props: { work: designPick, projectName: "form-trial" },
    },
    { name: "Building", props: { work: building, projectName: "launchpad" } },
    {
      name: "Open",
      props: { work: building, projectName: "launchpad", startsOpen: true },
    },
    {
      name: "Paused",
      props: { work: building, projectName: "launchpad", paused: true },
    },
    {
      name: "Open requests",
      props: {
        work: {
          ...building,
          settled: [],
          working: false,
          need: {
            kind: "requests",
            answerPage: "#answer",
            requests: [
              { id: "one", persona: "designer", text: "Pick a design" },
              {
                id: "two",
                persona: "product",
                text: "The check failed three times on the same step. Should the team try another way?",
              },
            ],
          },
        },
        projectName: "launchpad",
      },
    },
    { name: "Done", props: { work: done, projectName: "form-trial" } },
  ],
};
