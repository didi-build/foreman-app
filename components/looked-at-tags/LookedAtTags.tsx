import "./LookedAtTags.css";

export type LookedAtTagsVariant = "list" | "tag";

export type LookedAtTagsProps = {
  variant: LookedAtTagsVariant;
  tags?: string[];
};

export function LookedAtTags({ variant, tags = [] }: LookedAtTagsProps) {
  if (variant === "tag") {
    return (
      <li
        className="looked-at-tags__tag"
        data-component="looked-at-tags"
        data-variant="tag"
      >
        {tags[0] ?? ""}
      </li>
    );
  }

  return (
    <ul
      className="looked-at-tags"
      data-component="looked-at-tags"
      data-variant="list"
      aria-label="Looked at"
    >
      <li className="looked-at-tags__label">Looked at</li>
      {tags.map((tag) => (
        <li
          key={tag}
          className="looked-at-tags__tag"
          data-component="looked-at-tags"
          data-variant="tag"
        >
          {tag}
        </li>
      ))}
    </ul>
  );
}
