// Writes the file with which foreman.didi.build says that the Android app is its own, which
// Android asks for before the app may use the site's passkeys.
//
//   node scripts/android-asset-links.mjs <SHA-256 of the signing certificate>
//
// The certificate's hash is `signer` in the newest release's android.json
// (docs/runbooks/android-app.md).
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";
import { pathToFileURL } from "node:url";

const TARGET = "app/web/.well-known/assetlinks.json";
/** The key in app/android/app/temporary-key.p12. Anyone can sign an app with it. */
const TEMPORARY_SIGNER =
  "8e9fca79d70ba6c90e6809939d9a755d1d8dcc077fb5fe7f2817286e6f47918f";

export function assetLinks(signer) {
  const hex = (signer ?? "").replaceAll(":", "").toLowerCase();
  if (!/^[0-9a-f]{64}$/.test(hex)) {
    throw new Error("the certificate's SHA-256 must be 64 hex characters");
  }
  if (hex === TEMPORARY_SIGNER) {
    throw new Error(
      "this is the temporary key, which is public; make the real one first",
    );
  }
  return [
    {
      relation: [
        "delegate_permission/common.get_login_creds",
        "delegate_permission/common.handle_all_urls",
      ],
      target: {
        namespace: "android_app",
        package_name: "build.didi.foreman",
        sha256_cert_fingerprints: [hex.toUpperCase().match(/../g).join(":")],
      },
    },
  ];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const links = assetLinks(process.argv[2]);
    mkdirSync(dirname(TARGET), { recursive: true });
    writeFileSync(TARGET, `${JSON.stringify(links, null, 2)}\n`);
    console.log(`android-asset-links: wrote ${TARGET}`);
  } catch (error) {
    console.error(`android-asset-links: ${error.message}`);
    process.exit(1);
  }
}
