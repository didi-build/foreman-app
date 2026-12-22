import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { createSampleClient } from "../workspace/sample/sample-client.js";
import { App } from "./App.js";
import { SAMPLE_NOTICE } from "./sample-notice.js";
import "../../components/tokens.css";
import "./app.css";

const root = document.getElementById("root");
if (!root) {
  throw new Error("Missing #root");
}

const client = createSampleClient();

createRoot(root).render(
  <StrictMode>
    <BrowserRouter>
      <App client={client} notice={SAMPLE_NOTICE} />
    </BrowserRouter>
  </StrictMode>,
);
