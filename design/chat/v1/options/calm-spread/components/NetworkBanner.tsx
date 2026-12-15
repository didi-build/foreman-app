import "./calm-tokens.css";

export type NetworkBannerProps = {
  state: "offline" | "draft-waiting" | "catching-up";
};

/**
 * A network banner that sits below the top bar. Offline means the chat cannot
 * reach the network. Draft-waiting means a draft is queued to send. Catching-up
 * means the chat is bringing itself up to date.
 */
export function NetworkBanner({ state }: NetworkBannerProps) {
  const text =
    state === "offline"
      ? "Offline — your replies will be sent when you're back online."
      : state === "draft-waiting"
        ? "Draft saved — waiting to send."
        : "Catching up with the Council.";
  return (
    <p
      className={`network-banner network-banner--${state}`}
      role={state === "offline" ? "status" : "status"}
    >
      {text}
    </p>
  );
}
