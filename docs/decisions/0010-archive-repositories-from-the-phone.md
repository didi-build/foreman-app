# 0010. Archive a project's repository from the phone

- **Status:** accepted (Didi, 2026-12-29: "yes please")
- **Date:** 2026-12-29
- **Related:** Foreman's ADR 0134, point 5 (D-657), which holds the reasons for the GitHub App; [ADR 0009](./0009-flutter-app.md)

## Context

Archiving a project hides it and stops its work, and its repository on GitHub stayed open. Didi asked that the repository be archived too. GitHub allows that only to a key that could also delete repositories. Didi asked that such a key be of no use to someone who breaks into our servers, and that a fingerprint be needed to use it.

## Decision

1. The key belongs to a GitHub App of its own, `foreman-archiver`, which can administer repositories and nothing else. It is on Didi's phone only.
2. The private key goes into Android's key store as a key that only signs. The store gives it back to nobody, the app included. Each signature needs a fingerprint, or a face the phone counts as strong. A fingerprint added to the phone later ends the key.
3. Didi types the App ID and chooses the key file once. The app checks both with GitHub, keeps the key only when GitHub accepts it, and then deletes the file. When the phone does not allow that, the app asks Didi to.
4. The app calls GitHub itself, and nothing passes through Foreman's service. One fingerprint signs one proof, which is good for five minutes. The app trades it for a token that reaches one repository, makes the one change and gives the token back.
5. The fingerprint question names the repository. The app refuses Foreman's own repositories and any other owner's, whatever the service says.
6. Archiving does Foreman's part first, then the repository. When Didi backs out of the second, Settings shows that the repository is still open, with a button. Restoring does the repository first, because the team cannot work in one that is archived.
7. A browser only reads whether a repository is archived, which is public. It never holds the key.
8. On sample data there is none of this, because the sample's projects are named after real ones.

## Reasons

- **The key store, not a passkey that unlocks a stored key.** This was the first plan. A passkey for `foreman.didi.build` also answers our web page, and a hacked server decides what that page asks for. The key store answers only this app, and nothing has to be kept on a server.
- **A key that only signs, not an encrypted file.** An encrypted key is open for a moment whenever it is used. This one never is, so even a bad version of this app could do no more with one fingerprint than a proof of five minutes allows.

## Consequences

- A new phone, or a new fingerprint, needs a new key: made on the App's page on GitHub, where the old one is deleted.
- For the five minutes that a proof is good, it could reach every repository the GitHub App is installed on. It never leaves the phone except to GitHub.
- A bad version of the app is still a risk for one fingerprint at a time. Versions come only from this repository's releases, signed with Didi's key, and Android asks before each one.

## Tests

| Seam                                   | Test                                                                                                 |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| What is asked of GitHub, in what order | Dart test with GitHub at the HTTP client and the key store replaced                                  |
| The buttons and the words              | Widget tests of the whole app with the archiver replaced, and image tests                            |
| Android's key store and fingerprint    | By hand on an emulator with a throwaway key, whose signature `openssl` checked; then on Didi's phone |
