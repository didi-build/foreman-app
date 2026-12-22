// Runs Flutter on the app in app/, on the pinned version only, so `npm run check` stays the one
// command for the whole repository (ADR 0009).
//
//   node scripts/flutter-app.mjs check   format, analysis and tests
//   node scripts/flutter-app.mjs web     the web app, into dist/site/next (after Vite's build)
import { spawnSync } from "node:child_process";
import { cpSync, readFileSync, rmSync } from "node:fs";
import { homedir } from "node:os";
import { delimiter, join } from "node:path";

const APP = "app";
const WEB_BUILD = join(APP, "build/web");
/** Where the site serves the Flutter app until it replaces the React app at `/`. */
const WEB_PATH = "/next/";
const WEB_TARGET = `dist/site${WEB_PATH}`;

const PATH = [process.env.PATH, join(homedir(), ".flutter-sdk/bin")].join(delimiter);
const env = { ...process.env, PATH };

function stop(message) {
  console.error(`flutter-app: ${message}`);
  process.exit(1);
}

function run(command, args) {
  const { status } = spawnSync(command, args, { cwd: APP, env, stdio: "inherit" });
  if (status !== 0) stop(`${command} ${args.join(" ")} failed`);
}

function requirePinnedFlutter() {
  const { version } = JSON.parse(
    readFileSync(join(APP, "flutter-version.json"), "utf8"),
  );
  const { status, stdout } = spawnSync("flutter", ["--version", "--machine"], {
    env,
    encoding: "utf8",
  });
  if (status !== 0) {
    stop(`Flutter ${version} is not installed; run scripts/install-flutter.sh`);
  }
  const installed = stdout.match(/"frameworkVersion":\s*"([^"]+)"/)?.[1];
  if (installed !== version) {
    stop(
      `this needs Flutter ${version}, not ${installed}; run scripts/install-flutter.sh`,
    );
  }
}

const COMMANDS = {
  check() {
    run("flutter", ["pub", "get", "--enforce-lockfile"]);
    run("dart", ["format", "--output=none", "--set-exit-if-changed", "."]);
    run("flutter", ["analyze", "--no-pub"]);
    run("flutter", ["test", "--no-pub"]);
  },
  web() {
    run("flutter", ["pub", "get", "--enforce-lockfile"]);
    // Everything comes from the site itself, never from Google's servers.
    run("flutter", [
      "build",
      "web",
      "--release",
      "--no-pub",
      "--no-web-resources-cdn",
      `--base-href=${WEB_PATH}`,
    ]);
    rmSync(WEB_TARGET, { recursive: true, force: true });
    // The debugging symbols of Flutter's engine are 8 MB that no browser asks for.
    const filter = (file) => !file.endsWith(".symbols");
    cpSync(WEB_BUILD, WEB_TARGET, { recursive: true, filter });
  },
};

const command = COMMANDS[process.argv[2]];
if (!command || process.argv.length !== 3) stop("usage: flutter-app.mjs check | web");
requirePinnedFlutter();
command();
