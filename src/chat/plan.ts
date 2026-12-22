import type { PlanDraft, PlanEdit } from "./types.js";

export const EMPTY_PLAN: PlanDraft = {
  title: "",
  plan: "",
  direction: "",
  needsDidi: null,
  editedByHand: [],
};

/** Didi's edit always lands, and marks the part as written by hand. */
export function editByDidi(plan: PlanDraft, edit: PlanEdit): PlanDraft {
  const editedByHand = plan.editedByHand.includes(edit.part)
    ? plan.editedByHand
    : [...plan.editedByHand, edit.part];
  return { ...plan, [edit.part]: edit.value, editedByHand };
}

/** The Council's edit never replaces a part Didi wrote by hand (Foreman's ADR 0116 decision 3). */
export function editByCouncil(plan: PlanDraft, edit: PlanEdit): PlanDraft {
  if (plan.editedByHand.includes(edit.part)) return plan;
  return { ...plan, [edit.part]: edit.value };
}
