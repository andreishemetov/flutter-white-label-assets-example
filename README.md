# Flutter white-label assets example

Two fictional brands. Three shared features. One set of feature implementations.

Aurora and Ember are separate Flutter applications with original SVG artwork,
independent brand packages, and mocked authentication, profile, and settings flows.
The example accompanies [the article draft](medium-draft.md). A third, unbranded
`ui_kit_demo` application demonstrates using only Flutter and `ui_kit`.
`auth_demo` demonstrates hosting `feature_auth` independently.

## Requirements

- Flutter **3.41.0**, Dart **3.11.0** (the tested SDK; see `.fvmrc`).
- Chrome for `flutter run -d chrome`.
- Python 3 for the optional bundle verification script.

Open `white-label-assets.code-workspace` in VS Code or Cursor, or open this directory
in your editor. Run every Make command below from this repository root.

```sh
make bootstrap
make gen
make run-aurora
# In another terminal:
make run-ember
```

The native Android/iOS launch projects are included. Native builds require their
usual platform toolchains; verification for this example targets tests and web.
If you use FVM, prefix direct Flutter/Dart commands with `fvm`, or select the pinned
SDK in your editor. The Makefile assumes that the correct SDK is on PATH.

## Try the flows

Use **Fill demo account**, then **Continue**, or type:

- Email: `avery@example.com`
- Password: `demo1234`

An incorrect password demonstrates the branded error illustration. After sign-in,
edit the profile name and biography; the activity list updates. Open Settings,
change preferences, save to apply dark appearance, and sign out using the dialog.
The repository stores edits in memory until restart. This is a UI demonstration,
not production authentication; there is no backend, persisted session, or network API.

## Workspace

```text
apps/
  aurora_app/                 # Aurora entry point; depends on brand_aurora
  ember_app/                  # Ember entry point; depends on brand_ember
  ui_kit_demo/                # Standalone UI kit; three application-owned SVGs
  auth_demo/                  # Standalone authentication; three app-owned SVGs
packages/
  brands/
    brand_aurora/             # Concrete adapters + original files + FlutterGen
    brand_ember/
  features/
    feature_auth/            # AuthAssets + sign-in flow
    feature_profile/         # ProfileAssets + editable profile
    feature_settings/        # SettingsAssets + preferences and sign-out
  ui_kit/                    # AssetRef, UiKitAsstes, small shared widgets
  demo_domain/               # Models, repository contract, in-memory mock
medium-draft.md              # English article draft
article/
  images/                    # Architecture and UI figures
scripts/
  check_bundles.py
```

Each branded application owns its root widget, local SessionBloc, navigation,
theme, and app-local asset scope. AuroraAssetsScope and EmberAssetsScope group
their four Provider registrations above MaterialApp. There is no shared
application-composition package.
Brands contain only image files and ready-made feature/UI kit configurations.
Features never import a brand, another feature, or an application.

Each app provides the contracts it consumes above MaterialApp/navigation. Aurora
and Ember install UiKitAsstes, AuthAssets, ProfileAssets, and SettingsAssets;
auth_demo installs only AuthAssets and UiKitAsstes. Pages, dialogs, and sheets can
read the same configuration. It is selected at startup; live replacement would
require reactive reads and an explicit lifecycle strategy.

## Assets and deduplication

Each brand owns six files:

```text
assets/common/logo.svg
assets/common/empty_state.svg
assets/auth/welcome.svg
assets/profile/avatar.svg
assets/settings/notifications.svg
assets/settings/saved.svg
```

Eight semantic image references resolve to six distinct files per app, all owned
by the selected brand. `common.emptyState`,
`auth.errorIllustration`, and `profile.emptyActivity` return the same physical
package path. Contracts describe usage; files describe storage.

The artwork is original to this example. The exact-content check uses SHA-256 to
find identical bytes. It does not detect perceptually similar images. There are
no duplicate image copies within a brand. Branding remains independent: the two
brands intentionally own different artwork.

FlutterGen generates file accessors; it does not generate feature interfaces or
brand adapters. After adding or renaming files, update `pubspec.yaml` as needed,
run `make gen`, and implement any new semantic getter in both brands. Generated
files are included for convenient reading and must not be edited manually.

Flutter does **not** remove a declared image just because a getter is unused.
A selected dependency's declared assets are bundled. Keep each app dependent on
its own brand and inspect output with the SDK you ship. The bundle check verifies
this property for both branded builds and both standalone builds; it is not an APK size benchmark.

## Reusable widgets use explicit assets

`ui_kit` contains widgets and contracts, with no bundled image files or generated
asset accessors. `AvatarWidget` requires an ordinary `AssetRef`:

```dart
AvatarWidget(asset: context.read<UiKitAsstes>().avatar, size: 108)
```

Both Profile and Settings use this widget. Aurora and Ember each supply their own
`assets/profile/avatar.svg` through `UiKitAsstes.avatar`. Even when using `ui_kit`
on its own, the host application supplies the required reference.

All contract constructors require explicit, non-null references:

```dart
AuthAssets(
  welcomeIllustration: brandWelcome,
  errorIllustration: brandError,
)
```

There is no fallback resolver or package-owned default. Missing constructor
arguments are compile-time errors. File availability and Provider ancestry are
still verified at runtime. Reusing the same reference for several semantic roles
shares one physical file without copying it.

## Each feature can be hosted independently

Auth, Profile, and Settings depend on asset contracts rather than a brand or one
another. A host can provide the expected contracts from its own files and mount
only the selected feature. The [host-requirements table](AGENTS.md#host-requirements)
lists the exact providers and normal repository/session/callback dependencies.
Profile and Settings additionally read UiKitAsstes for the shared avatar.

Each host composes its selected feature providers directly in its application.
The runnable auth_demo shows independent
Auth hosting. Standalone Profile/Settings apps have not been added or separately
end-to-end tested. ui_kit_demo demonstrates shared widgets without any feature.

## Standalone UI kit app (no brand package)

```sh
make run-ui-kit-demo
```

Or choose **UI Kit Demo (Debug)** in VS Code/Cursor. Its only runtime dependencies
are the Flutter SDK and the local `ui_kit` package; there is no feature, domain, brand, or Provider dependency in the application.

The app owns three original SVGs in `apps/ui_kit_demo/assets/` and configures the
UI kit directly:

```dart
const uiKitDemoAssets = UiKitAsstes(
  avatar: AssetRef(path: 'assets/avatar.svg'),
  logo: AssetRef(path: 'assets/logo.svg'),
  emptyState: AssetRef(path: 'assets/empty_state.svg'),
);
```

Omitting `package` in `AssetRef` selects the host application's asset bundle.
For brand-package images, continue supplying the actual package name. There are
no implicit defaults in either case. The demo displays the shared avatar, cards,
and headings, with a working details dialog and dark appearance switch.

`make test`, `make build-web`, and `make check-bundles` include the standalone app.
Its checks verify local-image loading, component interactions, small-phone layout,
and a bundle with three own SVGs and no brand-package artwork.

## Standalone authentication app

```sh
make run-auth-demo
```

Or choose **Auth Demo (Debug)**. This host uses the real `feature_auth` screen and
Bloc, the existing in-memory `MockAccountRepository`, `ui_kit`, and Provider.
It has no brand, profile-feature, or settings-feature dependency.

The host owns three original SVGs: two for authentication and one for the shared avatar.
It supplies the existing auth contract:

```dart
const authDemoAssets = AuthAssets(
  welcomeIllustration: AssetRef(path: 'assets/welcome.svg'),
  errorIllustration: AssetRef(path: 'assets/error.svg'),
);
```

The host registers both contracts in a `MultiProvider` above `MaterialApp`:

```dart
Provider<AuthAssets>.value(value: authDemoAssets),
Provider<UiKitAsstes>.value(value: authDemoUiKitAssets),
```

The signed-in page reads the avatar from that provider:

```dart
AvatarWidget(asset: context.read<UiKitAsstes>().avatar, size: 108)
```

`authDemoUiKitAssets` supplies the local avatar and explicitly reuses the welcome
and error image references for its logo/empty-state slots. Both contracts share
three physical SVGs; no extra image files or constructor forwarding are needed.

`AuthPage` receives
the repository and a callback; the host handles the signed-in result by showing a
small account summary. Sign out returns to the form. Invalid credentials display
the application's error illustration. Use `avery@example.com` / `demo1234`, or
**Fill demo account**. Everything is mocked and resets when the app restarts.

`AuthPage.description` is optional, allowing this one-flow host to explain its
scope without changing the existing text in the two branded applications.
The normal test/build/bundle commands include this app and check its actual
runtime dependency graph and three own image files.

## Verify

```sh
make analyze
make test
make build-web
make check-bundles
```

Each app has a real sign-in/edit/settings/sign-out widget journey, a small-phone
layout smoke test, and an asset availability / brand isolation test. The separate
Python check inspects release web files and compares their bytes with the sources.

See [the verification record](VERIFICATION.md) for the actual checks and their limits.

## Add another brand

1. Add a workspace brand package with its own artwork and asset declarations.
2. Configure FlutterGen with package-aware output and generate accessors.
3. Expose the required configurations from the brand facade and register their
   providers in the host application.
4. Add an app entry point with its theme seed and only that brand dependency.
5. Verify the app flow and inspect its built asset bundle.

No existing feature implementation needs to change to add a brand. New semantic
roles require updating their interface, required constructor arguments, and asset-loading tests.
Every brand must supply a reference. Dart catches incomplete custom implementations
and omitted constructor arguments; Provider ancestry and file availability require
runtime checks.

All names, data, and artwork in this repository are fictional.


## Coding agents

The repository includes English project instructions and three asset workflows
for Codex, Claude Code, and Cursor: defining feature contracts, creating a brand,
and adding an image. See [agent workflows and examples](docs/agent-workflows.md).
The shared project guide is [AGENTS.md](AGENTS.md); Claude also has a
[CLAUDE.md](CLAUDE.md) entry point.
