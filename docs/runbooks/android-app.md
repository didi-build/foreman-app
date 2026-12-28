# Android app runbook

**Purpose:** install the app, release a version, and give it its real signing key.

## Install it the first time

1. On the phone, open <https://github.com/didi-build/foreman-app/releases/latest> and tap `foreman.apk`.
2. Open the downloaded file. Android asks once to allow installs from the browser.
3. Open Foreman. From now on a pill at the top says when a newer version is ready, and one tap on it downloads and installs it. The first update asks once to allow installs from Foreman itself.

## Release a version

Merge a pull request that changes `app/`. The Android workflow builds the app, signs it and publishes the release a few minutes later. The version is `0.1.<run number>`.

To take a bad version back, revert the pull request. That makes a new, higher version. Android refuses to go back to a lower one, so deleting a release does not help a phone that already has it.

## Make the real signing key

Didi does this once, on a laptop with Java and the GitHub CLI. Until then the app is signed with the temporary key, `app/android/app/temporary-key.p12`, which is public, and it shows sample data only. The first release with the real key signs in to Foreman.

1. Make the key. Choose a long password and keep it in the password manager.

   ```bash
   keytool -genkeypair -storetype PKCS12 -keystore foreman-android.p12 -alias foreman \
     -keyalg RSA -keysize 4096 -validity 18250 -dname "CN=Foreman"
   ```

2. Store a copy of `foreman-android.p12` in the password manager too. **If both the key and its copy are lost, no new version can ever install over the app.**
3. Give it to the release job. The first command reads the file, the second asks for the password.

   ```bash
   base64 < foreman-android.p12 | gh secret set ANDROID_KEY --repo didi-build/foreman-app
   gh secret set ANDROID_KEY_PASSWORD --repo didi-build/foreman-app
   ```

4. Delete `foreman-android.p12` from the laptop.
5. Make a release with it: on GitHub, open Actions, then Android, then "Run workflow" on `main`.
6. The app says the next version has a new signing key. Tap it to download, remove the app, then open the downloaded file. This happens once.

7. Let the app use passkeys. Read `signer` in [android.json](https://github.com/didi-build/foreman-app/releases/latest/download/android.json) of that release, then open a pull request with what this writes:

   ```bash
   node scripts/android-asset-links.mjs <signer>
   ```

   Foreman needs the same value as `app.androidCertificate` in its `infra/kubernetes/settings/production.json`, in the form the file has it, with colons. Until both are there, Android signs in with Google only.

Only the build step of a run on `main` reads the key. A pull request never does.

## Build it on a laptop

```bash
scripts/install-flutter.sh
cd app
flutter build apk --release --target-platform android-arm64
```

A build made this way is version 0.1.0, signed with the temporary key. Android refuses to install it over a released version.
