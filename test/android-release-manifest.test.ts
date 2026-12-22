// Seam: the description of an Android release between the release job, which writes it, and the
// installed app, which reads it (unit). The example file is the one the app's own test reads
// (app/test/platform/app_release_test.dart), so a change on either side fails.
import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { androidRelease } from "../scripts/android-release-manifest.mjs";

const release = { build: 12, version: "0.1.12", signer: "c".repeat(64) };

describe("the Android release's description", () => {
  it("is what the installed app reads", () => {
    const example = JSON.parse(
      readFileSync("app/test/fixtures/android-release.json", "utf8"),
    ) as unknown;
    expect(androidRelease(Buffer.from("test"), release)).toEqual(example);
  });

  it("refuses a build, a version or a signer the app could not use", () => {
    const apk = Buffer.from("test");
    expect(() => androidRelease(apk, { ...release, build: Number.NaN })).toThrow(
      "build",
    );
    expect(() => androidRelease(apk, { ...release, build: 0 })).toThrow("build");
    expect(() => androidRelease(apk, { ...release, version: "0.1" })).toThrow(
      "version",
    );
    expect(() => androidRelease(apk, { ...release, signer: "" })).toThrow("signer");
  });
});
