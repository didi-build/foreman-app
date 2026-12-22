// Describes a built Android app in `android.json`, which the installed app reads to offer its next
// version (app/lib/platform/updates/app_release.dart).
//
// Usage: node scripts/android-release-manifest.mjs <apk> <build> <version> <signer> <out>
//   <signer> is the SHA-256 of the signing certificate, as `apksigner verify --print-certs` says.
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

const RELEASES = "https://github.com/didi-build/foreman-app/releases/download";
/** The app's file name in every release. */
export const APK_NAME = "foreman.apk";

/** The description of `apk`, a file's bytes, released as `v<version>`. */
export function androidRelease(apk, { build, version, signer }) {
  if (!Number.isSafeInteger(build) || build < 1) {
    throw new Error("the build must be a whole number above 0");
  }
  if (!/^\d+\.\d+\.\d+$/.test(version))
    throw new Error("the version must be like 0.1.12");
  if (!/^[0-9a-f]{64}$/.test(signer)) throw new Error("the signer must be a SHA-256");
  return {
    schema: 1,
    build,
    version,
    apk: `${RELEASES}/v${version}/${APK_NAME}`,
    bytes: apk.length,
    sha256: createHash("sha256").update(apk).digest("hex"),
    signer,
  };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [apk, build, version, signer, out] = process.argv.slice(2);
  if (!out) {
    console.error(
      "usage: android-release-manifest.mjs <apk> <build> <version> <signer> <out>",
    );
    process.exit(1);
  }
  const release = androidRelease(readFileSync(apk), {
    build: Number(build),
    version,
    signer,
  });
  writeFileSync(out, `${JSON.stringify(release, null, 2)}\n`);
}
