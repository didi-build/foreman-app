import { exampleButtonGallery } from "../components/example-button/example-button.gallery.js";
import { lookedAtTagsGallery } from "../components/looked-at-tags/looked-at-tags.gallery.js";
import { messageBubbleGallery } from "../components/message-bubble/message-bubble.gallery.js";
import { milestoneLineGallery } from "../components/milestone-line/milestone-line.gallery.js";
import { planCardGallery } from "../components/plan-card/plan-card.gallery.js";
import { projectPickerGallery } from "../components/project-picker/project-picker.gallery.js";
import { questionGallery } from "../components/question/question.gallery.js";
import { runningCostGallery } from "../components/running-cost/running-cost.gallery.js";
import { stuckLineGallery } from "../components/stuck-line/stuck-line.gallery.js";
import { summaryMarkerGallery } from "../components/summary-marker/summary-marker.gallery.js";
import type { GalleryEntry } from "./lib/types.js";

export const galleryEntries: GalleryEntry[] = [
  exampleButtonGallery,
  messageBubbleGallery,
  questionGallery,
  planCardGallery,
  lookedAtTagsGallery,
  milestoneLineGallery,
  stuckLineGallery,
  runningCostGallery,
  summaryMarkerGallery,
  projectPickerGallery,
];
