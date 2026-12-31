# Verification record

Verified locally with Flutter 3.41.0 / Dart 3.11.0.

| Check | Result |
| --- | --- |
| `flutter analyze --no-pub` | No issues |
| Dart formatting check | Source and test formatting checked |
| Aurora widget tests | 3 passed |
| Ember widget tests | 3 passed |
| UI kit widget test | 1 passed: explicitly supplied package reference loaded |
| Aurora release web build | Passed |
| Ember release web build | Passed |
| Release bundle file inspection | Each app: 6 own-brand SVGs, 0 ui_kit images, 0 other-brand files |
| Source exact-content duplicate scan | 0 duplicate SVG files within either brand |
| Browser inspection | Both apps opened, signed in, Profile and Settings rendered |
| Article screenshots | Six real local web screenshots captured |
| Publishable text scan | No employer identifiers or absolute user paths found |

The widget journeys cover an incorrect sign-in attempt, successful sign-in,
profile editing, saving dark appearance, and confirmed sign-out. Asset tests
load all semantic references and verify the shared empty-state path. A separate
small-phone test checks the authentication layout at 390 × 844 logical pixels.

Web builds completed with a Flutter icon-font warning referencing the optional
CupertinoIcons family. This example uses Material icons and rendered correctly
in the browser; the warning is not an asset-isolation failure.

Android and iOS launch projects are included but native builds and device runs
were not performed. No APK size savings were measured. Package-level declared
assets are not individually removed based on getter usage. Byte hashes do not
detect visually similar images with different encodings.

See `Makefile` and `scripts/check_bundles.py` to reproduce the checks. Re-run them
when changing assets, dependency declarations, generated accessors, or the SDK.

The avatar integration checks the package owner chosen by each brand, including
its use in Settings. All references are explicit and constructor arguments are
required. `ui_kit` and feature packages contain no image files or default/fallback
implementation. The former UI kit avatar now belongs to `brand_ember`; the
rendered UI is preserved without adding an extra image to Aurora's bundle.

When migrating an existing checkout, stale Flutter test asset bundles may need
`flutter clean` in the affected app before rerunning its tests. The final Ember
checks passed after rebuilding its cached asset bundle.
