import { FilterRow } from "../../components/filter-row/FilterRow.js";
import type { Workspace } from "../workspace/types.js";
import { needingDidi } from "../workspace/work.js";

const ALL = "";

export type ProjectFilterProps = {
  workspace: Workspace;
  projectId?: string;
  /** Shows how many things wait for Didi in each project. */
  showsNeeds?: boolean;
  onFilter: (projectId?: string) => void;
};

/** "All projects", then one button per project. */
export function ProjectFilter({
  workspace,
  projectId = ALL,
  showsNeeds = false,
  onFilter,
}: ProjectFilterProps) {
  return (
    <FilterRow
      label="Project"
      options={[
        { value: ALL, label: "All projects" },
        ...workspace.projects.map(({ id, name }) => ({
          value: id,
          label: name,
          count: showsNeeds ? needingDidi(workspace, id).length : 0,
        })),
      ]}
      value={projectId}
      onChange={(value) => onFilter(value === ALL ? undefined : value)}
    />
  );
}
