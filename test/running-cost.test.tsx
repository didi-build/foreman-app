// @vitest-environment jsdom
import { describe, expect, it } from "vitest";
import { render } from "@testing-library/react";
import { RunningCost } from "../components/running-cost/RunningCost.js";

describe("RunningCost.js", () => {
  it("renders the cost when loaded", () => {
    const { container } = render(<RunningCost cost={0.42} />);
    expect(container.textContent).toBe("$0.42");
    expect(container.querySelector(".running-cost--placeholder")).toBeNull();
  });

  it("renders loading placeholder with matching aria-label", () => {
    const { container } = render(<RunningCost loading={true} />);
    const element = container.querySelector(".running-cost")!;
    const loadingText = "Loading cost…";

    expect(element.textContent).toBe(loadingText);
    expect(element.getAttribute("aria-label")).toBe(loadingText);
    expect(element.classList.contains("running-cost--placeholder")).toBe(true);
  });

  it("renders error placeholder with matching aria-label", () => {
    const { container } = render(<RunningCost error={true} />);
    const element = container.querySelector(".running-cost")!;
    const errorText = "Cost couldn't load";

    expect(element.textContent).toBe(errorText);
    expect(element.getAttribute("aria-label")).toBe(errorText);
    expect(element.classList.contains("running-cost--placeholder")).toBe(true);
  });

  it("renders offline placeholder with matching aria-label", () => {
    const { container } = render(<RunningCost offline={true} />);
    const element = container.querySelector(".running-cost")!;
    const offlineText = "Offline — cost not shown";

    expect(element.textContent).toBe(offlineText);
    expect(element.getAttribute("aria-label")).toBe(offlineText);
    expect(element.classList.contains("running-cost--placeholder")).toBe(true);
  });

  it("renders default value when cost is undefined and no states are active", () => {
    const { container } = render(<RunningCost />);
    expect(container.textContent).toBe("$0.00");
    expect(container.querySelector(".running-cost--placeholder")).toBeNull();
  });

  it("prioritizes loading state over others", () => {
    const { container } = render(
      <RunningCost loading={true} error={true} offline={true} />,
    );
    const element = container.querySelector(".running-cost")!;
    const loadingText = "Loading cost…";

    expect(element.textContent).toBe(loadingText);
    expect(element.getAttribute("aria-label")).toBe(loadingText);
  });

  it("prioritizes error state over offline", () => {
    const { container } = render(<RunningCost error={true} offline={true} />);
    const element = container.querySelector(".running-cost")!;
    const errorText = "Cost couldn't load";

    expect(element.textContent).toBe(errorText);
    expect(element.getAttribute("aria-label")).toBe(errorText);
  });
});
