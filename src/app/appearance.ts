// Light, dark or the phone's own setting. A choice of this phone, so it stays on it.
import { useEffect, useState } from "react";
import type { Appearance } from "../ui/SettingsPage.js";

const STORAGE_KEY = "foreman-appearance";

function readAppearance(): Appearance {
  const stored = localStorage.getItem(STORAGE_KEY);
  return stored === "light" || stored === "dark" ? stored : "auto";
}

export function useAppearance() {
  const [appearance, setAppearance] = useState(readAppearance);
  useEffect(() => {
    localStorage.setItem(STORAGE_KEY, appearance);
    const { dataset } = document.documentElement;
    if (appearance === "auto") delete dataset.theme;
    else dataset.theme = appearance;
  }, [appearance]);
  return [appearance, setAppearance] as const;
}
