# Publishing notes

Title: **White-Label Assets in Flutter: Shared Features, Different Brands**

Subtitle: **Two brands, three reusable features, and two standalone demos with typed asset contracts.**

Suggested tags: Flutter, Dart, Software Architecture, Mobile Development, White Label.

The root `medium-draft.md` is the English article. Its examples use fictional names
and original demo artwork. Companion repository:
[flutter-white-label-assets-example](https://github.com/andreishemetov/flutter-white-label-assets-example).
Local additions need to be pushed before readers can access them there; only do so
when the user requests it.

## Claims to preserve

- Each feature can be hosted independently of brands and other features by supplying
  its asset providers and ordinary repository/session/callback dependencies.
- Profile and Settings also consume UiKitAsstes through their shared avatar UI.
- auth_demo is the runnable standalone feature example; separate standalone
  Profile/Settings apps and their end-to-end tests have not been created.
- Constructors require references. Missing providers/files are runtime concerns.
- The packages have no default artwork or fallback mechanism. No per-image tree
  shaking or measured APK/native download-size savings are claimed.
- Hash checks cover identical bytes, not perceptual duplicates. Bundle/runtime
  checks cover the four current apps with the tested SDK.

## Figures

Upload the files referenced by Markdown image links in the root article. Those
links resolve under `article/images/`; paths from this notes file start at `images/`.
The draft uses the architecture figure, four branded screenshots, and the standalone
UI kit screenshot. Other branded screenshots remain available as optional figures.
Use `images/architecture.png` for Medium; keep `images/architecture.svg` as the
editable vector source. There is no separate standalone-auth screenshot yet.

Recheck versions and verification results before publication. Native Android/iOS
projects are included but native builds/device runs were not verified. Choose a
license explicitly if publishing the code under one; none has been selected here.
