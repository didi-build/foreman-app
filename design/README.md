# Design

[BRIEF.md](BRIEF.md) says who the app is for, how it should feel and which visual choices are fixed. Read it before changing how the app looks. A choice marked Open can be proposed; once Didi picks, it is written there as Locked.

The look itself is code: the tokens and the components in `app/lib/design/`, and the pages in `app/lib/screens/`. `app/test/images/` holds a picture of each page in light and dark. After a change to the look, make them again with `flutter test --update-goldens` in `app/`, and look at each one that changed.
