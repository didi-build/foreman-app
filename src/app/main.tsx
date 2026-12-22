import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { createLiveClient, SIGN_IN_URL } from "../workspace/live/live-client.js";
import { createSampleClient } from "../workspace/sample/sample-client.js";
import { App } from "./App.js";
import { SAMPLE_NOTICE } from "./sample-notice.js";
import "../../components/tokens.css";
import "./app.css";

const root = document.getElementById("root");
if (!root) {
  throw new Error("Missing #root");
}

/** The one address where Foreman's service answers (Foreman's ADR 0126, D-584). */
const LIVE_HOST = "foreman.didi.build";

const app =
  window.location.hostname === LIVE_HOST ? (
    <App client={createLiveClient()} signInUrl={SIGN_IN_URL} />
  ) : (
    <App client={createSampleClient()} notice={SAMPLE_NOTICE} />
  );

createRoot(root).render(
  <StrictMode>
    <BrowserRouter>{app}</BrowserRouter>
  </StrictMode>,
);
