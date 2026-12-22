// Opens the built Flutter web app in a real browser and uses it: the seam between Flutter's own
// tests, which never leave Dart, and the site as served. It checks that the engine starts, that the
// chat answers, that a link to a thread works, and that an unsent message is still there after a
// reload. A page error or a request that fails, or that leaves the site, fails the check.
//
//   node scripts/web-app-smoke.mjs <address of the app>
//
// It uses the machine's Chrome, or the browser at BROWSER_PATH.
import assert from "node:assert/strict";
import { chromium } from "playwright-core";

const address = process.argv[2];
if (!address) {
  console.error("usage: web-app-smoke.mjs <address of the app>");
  process.exit(1);
}

const { BROWSER_PATH } = process.env;
const browser = await chromium.launch(
  BROWSER_PATH ? { executablePath: BROWSER_PATH } : { channel: "chrome" },
);

try {
  const page = await browser.newPage({ viewport: { width: 375, height: 812 } });
  page.setDefaultTimeout(30_000);
  const problems = [];
  page.on("pageerror", (error) => problems.push(`error: ${error.message}`));
  page.on("requestfailed", (request) => problems.push(`failed: ${request.url()}`));
  page.on("request", (request) => {
    const url = new URL(request.url());
    const isOwn = url.origin === new URL(address).origin;
    if (!isOwn && !["data:", "blob:"].includes(url.protocol)) {
      problems.push(`left the site: ${url.origin}`);
    }
  });

  const message = page.getByRole("textbox", { name: "Message" });
  const says = (text) => page.getByText(text).first().waitFor();

  await page.goto(address);
  await message.waitFor();
  await message.click();
  await page.keyboard.type("What is running?");
  await page.keyboard.press("Enter");
  await says("You: What is running?");
  await says(/moving along/);

  await page.keyboard.type("Half a thought");
  await page.reload();
  await message.waitFor();
  // Flutter puts the text into the page's own box once the box is in use.
  await message.click();
  assert.equal(await message.inputValue(), "Half a thought");

  await page.goto(`${address}#/thread/dark-theme`);
  await page.getByRole("button", { name: /^Back to the main chat/ }).click();
  await page.getByRole("group", { name: "Main chat" }).waitFor();

  assert.deepEqual(problems, []);
  console.log("web-app-smoke: the chat opens, answers and keeps what was not sent");
} finally {
  await browser.close();
}
