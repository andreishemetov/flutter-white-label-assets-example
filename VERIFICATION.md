# Verification record

Verified locally with Flutter 3.41.0 / Dart 3.11.0.

| Check | Result |
| --- | --- |
| `flutter analyze --no-pub` | No issues |
| Dart formatting check | Source and test formatting checked |
| Aurora widget tests | 3 passed |
| Ember widget tests | 3 passed |
| Standalone UI kit demo tests | 3 passed: local assets, dialog/theme, phone layout |
| Standalone auth demo tests | 3 passed: own assets, failed/successful sign-in and sign-out, phone flow |
| UI kit widget test | 1 passed: explicitly supplied package reference loaded |
| Aurora release web build | Passed |
| Ember release web build | Passed |
| Standalone UI kit demo release web build | Passed |
| Standalone auth demo release web build | Passed |
| Auth demo runtime workspace dependencies | feature_auth, ui_kit, demo_domain only |
| Auth demo release bundle | 3 app-owned SVGs, no brand/package images |
| Standalone runtime workspace dependencies | ui_kit only; no brands/features/domain |
| Standalone release bundle | 3 app-owned SVGs, no package/brand images |
| Release bundle file inspection | Each app: 6 own-brand SVGs, 0 ui_kit images, 0 other-brand files |
| Source exact-content duplicate scan | 0 duplicate SVG files within either brand |
| Browser inspection | Both apps opened, signed in, Profile and Settings rendered |
| Article screenshots | Branded app screenshots plus the standalone demo |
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

The standalone app was also opened in a local browser: its application images
rendered, the details dialog opened/closed, and the theme switch changed state.
All thirteen current tests pass. Android/iOS builds were not run for the standalone apps.

Auth demo now registers both AuthAssets and UiKitAsstes in MultiProvider above
MaterialApp. Its signed-in page reads the avatar from UiKitAsstes; the integration
test verifies that the page receives the provided configuration and reference.

Application composition, session Blocs, and Provider registration now live in each
branded app. Brand facades expose their own inventories and depend only on feature
and UI kit contracts. Code generation, analysis, all 13 tests, four release web
builds, and runtime/bundle isolation checks passed after this migration.
