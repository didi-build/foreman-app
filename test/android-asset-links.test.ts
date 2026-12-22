// Seam: the file that ties the Android app to the site for passkeys (unit). Android reads it from
// the site, so its shape is Android's.
import { describe, expect, it } from "vitest";

import { assetLinks } from "../scripts/android-asset-links.mjs";

describe("the site's word for the Android app", () => {
  it("names the app and its certificate, as Android writes it", () => {
    const [link] = assetLinks("ab".repeat(32));
    expect(link!.target).toEqual({
      namespace: "android_app",
      package_name: "build.didi.foreman",
      sha256_cert_fingerprints: [Array.from({ length: 32 }, () => "AB").join(":")],
    });
    expect(link!.relation).toContain("delegate_permission/common.get_login_creds");
  });

  it("refuses the temporary key, which anyone can sign with, and what is no hash", () => {
    const temporary =
      "8e9fca79d70ba6c90e6809939d9a755d1d8dcc077fb5fe7f2817286e6f47918f";
    expect(() => assetLinks(temporary)).toThrow(/public/);
    for (const bad of [undefined, "", "zz".repeat(32), "ab"]) {
      expect(() => assetLinks(bad)).toThrow(/64 hex/);
    }
  });
});
