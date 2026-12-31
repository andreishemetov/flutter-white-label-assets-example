# White-Label Assets in Flutter: Shared Features, Different Brands

*Two brands, three reusable features, and two standalone demos with typed asset contracts.*

[Companion repository on GitHub](https://github.com/andreishemetov/flutter-white-label-assets-example)

Building a second branded Flutter app often starts with a reassuring thought: we already have the features. Change the theme, replace the logo, and we should be close.

Then we open the asset folders.

Authentication has its own welcome illustration. Profile has an empty state that looks suspiciously like the one in another package. Settings imports a generated image class with the first app's name in it. A shared package contains files that only one brand needs.

The screens are reusable, but their visual dependencies are not.

I wanted a small boundary that would let a feature say, “I need a welcome illustration,” while leaving the application to decide what that illustration should be. I also wanted the files to have a clear owner, so reusing an image would not mean copying it into another folder.

This article builds that boundary in a runnable example: two fictional brands, Aurora and Ember, sharing authentication, profile, and settings. The same packages can also be hosted without either brand; two small standalone demos make that independence visible.

![Aurora uses the shared authentication screen with its own artwork and color palette.](article/images/aurora-auth.png)

## What the example needs to do

Before choosing an abstraction, I wrote down the behavior I wanted:

- A feature should work with either brand or on its own, without importing a brand package.
- A standalone host should configure only the asset contracts its selected UI needs.
- Each brand should own its files and their generated accessors.
- Two feature requirements should be able to point to one physical file.
- A branded application should depend only on its selected brand; an unbranded host may own its files.
- Missing contract implementations should be visible during development.
- The example should contain real UI flows, so the wiring can be tested.

There is one distinction to keep in mind throughout the implementation: **a semantic asset requirement and an image file are different things**.

`errorIllustration` describes a role in a screen. `assets/common/empty_state.svg` describes a file. Several roles can use that file, and another brand can make a different choice.

## Start with the workspace

Here is the part of the repository that matters for asset ownership:

```text
apps/
  aurora_app/
  ember_app/
  ui_kit_demo/       # Standalone app without a brand or feature dependency
  auth_demo/         # Standalone host for the authentication feature
packages/
  brands/
    brand_aurora/
    brand_ember/
  features/
    feature_auth/
    feature_profile/
    feature_settings/
  ui_kit/
  demo_domain/
```

The applications are small entry points. The features contain the screens and their state. The brand packages contain the brand-specific artwork and the adapters that satisfy the feature contracts.

`ui_kit` holds the shared asset reference and visual primitives. `demo_domain` supplies the models and an in-memory repository. Each application owns its root widget, session state, navigation, and Provider wiring.

There is no shared application-composition package. Brand packages only supply image references and typed configurations; feature packages contain the reusable flows.

The repository uses a Dart pub workspace, so dependency resolution and the lockfile are shared. Its packages still have explicit dependencies. Neither feature code nor its public asset contracts need to know that Aurora or Ember exists.

## Give a file its package identity

Flutter package assets need both a path and a package owner. Keeping only the path makes it easy to look for a file in the application bundle under the wrong key.

I use a small value object:

```dart
final class AssetRef {
  const AssetRef({required this.path, this.package});

  final String path;
  final String? package;

  String get keyName => package == null ? path : 'packages/$package/$path';

  Widget svg({
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    String? semanticLabel,
  }) => SvgPicture.asset(
    path,
    package: package,
    width: width,
    height: height,
    fit: fit,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}
```

The full implementation also has a raster-image helper. The SVG helper is the one used by this demo.

An `AssetRef` does not load or copy anything by itself. It preserves the information needed to load the file later. The same reference can be passed around without introducing another physical image.

I kept this type deliberately small. A production application might need separate types for animations, localized assets, or remote images. Those requirements do not need to be solved to establish ownership for bundled illustrations.

## Let features describe what they need

Authentication declares two roles and offers a ready-to-use immutable configuration:

```dart
import 'package:ui_kit/ui_kit.dart';

abstract interface class AuthAssets {
  const factory AuthAssets({
    required AssetRef welcomeIllustration,
    required AssetRef errorIllustration,
  }) = _AuthAssets;

  AssetRef get welcomeIllustration;
  AssetRef get errorIllustration;
}

final class _AuthAssets implements AuthAssets {
  const _AuthAssets({required this.welcomeIllustration, required this.errorIllustration});

  @override
  final AssetRef welcomeIllustration;
  @override
  final AssetRef errorIllustration;
}
```

The other contracts follow the same required-constructor pattern; here are their semantic getters. Profile has its own illustration contract (the reusable avatar belongs to the UI kit):

```dart
abstract interface class ProfileAssets {
  AssetRef get emptyActivity;
}
```

Settings asks for a notifications illustration and a saved-state illustration. The shared UI contract contains the logo and a general empty state:

```dart
abstract interface class SettingsAssets {
  AssetRef get notificationsIllustration;
  AssetRef get savedIllustration;
}

abstract interface class UiKitAsstes {
  AssetRef get avatar;
  AssetRef get logo;
  AssetRef get emptyState;
}
```

These are semantic interfaces. They do not expose directory names, generated classes, or a particular brand's naming conventions. Their public constructors create private value implementations, so a host can build a configuration without writing its own `implements AuthAssets` class.

When a feature grows, add its semantic getter and required constructor argument together. Dart catches incomplete implementations and brand configurations that omit the new argument. File availability and widget provider ancestry still need runtime checks.

This does not prove that the file exists or that a provider is present above a widget. Those are separate properties, and we will test them separately.

## Group contracts in a brand configuration

AuroraAssets and EmberAssets expose separate `common`, `auth`, `profile`, and
`settings` configurations. They are simple concrete facades, with no shared base
asset aggregate or application dependency.

Keeping these groups separate gives a role useful context. Two features might
both need an error illustration while choosing different images. A brand can also
map several roles to the same file. Each app registers the configurations its
screens actually consume; a standalone host needs only its selected contracts.

## Put the files in the brand

Aurora owns this asset tree:

```text
brand_aurora/
  assets/
    common/
      logo.svg
      empty_state.svg
    auth/
      welcome.svg
    profile/
      avatar.svg
    settings/
      notifications.svg
      saved.svg
```

Ember has the same roles, using files in its own brand package. All illustrations in the example were created for the demo.

Each package declares its asset directories and enables package-aware FlutterGen output. For Aurora, the relevant configuration is:

```yaml
flutter:
  assets:
    - assets/common/
    - assets/auth/
    - assets/profile/
    - assets/settings/

flutter_gen:
  output: lib/src/gen/
  assets:
    outputs:
      package_parameter_enabled: true
      class_name: AuroraFiles
  integrations:
    flutter_svg: true
```

FlutterGen provides typed access to the files. Our interfaces describe what the features need. A small brand class connects the two through required constructors:

```dart
AssetRef _asset(String path) => AssetRef(path: path, package: AuroraFiles.package);

final class AuroraAssets {
  const AuroraAssets();

  UiKitAsstes get common => UiKitAsstes(
    logo: _asset(AuroraFiles.common.logo.path),
    emptyState: _asset(AuroraFiles.common.emptyState.path),
    avatar: _asset(AuroraFiles.profile.avatar.path),
  );

  AuthAssets get auth => AuthAssets(
    welcomeIllustration: _asset(AuroraFiles.auth.welcome.path),
    errorIllustration: _asset(AuroraFiles.common.emptyState.path),
  );

  ProfileAssets get profile =>
      ProfileAssets(emptyActivity: _asset(AuroraFiles.common.emptyState.path));

  SettingsAssets get settings => SettingsAssets(
    notificationsIllustration: _asset(AuroraFiles.settings.notifications.path),
    savedIllustration: _asset(AuroraFiles.settings.saved.path),
  );
}
```

Each constructor returns the non-null contract used by the feature. Aurora and
Ember supply an explicit reference for every image role.

The Ember implementation follows the same contracts and uses `EmberFiles`. The features stay unchanged.

## Reuse files through mappings

Here is the part that removes a common source of duplication.

Aurora maps three semantic roles to one file:

| Requirement | Physical file in `brand_aurora` |
| --- | --- |
| `common.emptyState` | `assets/common/empty_state.svg` |
| `auth.errorIllustration` | `assets/common/empty_state.svg` |
| `profile.emptyActivity` | `assets/common/empty_state.svg` |

The adapters each return a reference to that same package path. There is no `auth/error.svg` copy and no `profile/empty.svg` copy.

Across the composed contracts, each app exposes eight semantic image references backed by six distinct files in its selected brand package.

This is an ownership convention supported by typed mappings. It is not an automatic deduplication engine. If someone copies the same file under another name, an interface will not discover it. The example includes a byte-hash check for identical files; visually similar images with different bytes would need a separate comparison process.

The directory name `common` also does not create sharing on its own. Sharing happens because several adapters return the same reference.

## Install providers once, above navigation

The branded apps group their provider registration in app-local widgets:
AuroraAssetsScope and EmberAssetsScope. For example:

```dart
class AuroraAssetsScope extends StatelessWidget {
  const AuroraAssetsScope({
    required this.child,
    this.assets = const AuroraAssets(),
    super.key,
  });

  final Widget child;
  final AuroraAssets assets;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<UiKitAsstes>.value(value: assets.common),
      Provider<AuthAssets>.value(value: assets.auth),
      Provider<ProfileAssets>.value(value: assets.profile),
      Provider<SettingsAssets>.value(value: assets.settings),
    ],
    child: child,
  );
}
```

AuroraApp wraps its root content with `AuroraAssetsScope(assets: _assets, child: ...)`;
EmberApp uses EmberAssetsScope. Each scope sits above MaterialApp/navigation, so
pages, dialogs, and bottom sheets can read the same configuration. These small
widgets contain provider registration; session state, themes, and navigation
remain in the applications. Standalone hosts register only their own contracts.

Inside authentication, the feature reads its own interface:

```dart
final assets = context.read<AuthAssets>();

assets.welcomeIllustration.svg(
  height: 190,
  semanticLabel: 'Welcome illustration',
);
```

There is no import from `brand_aurora` in that widget. The feature does not choose a file and does not search for a brand name.

The example selects its brand at startup, so a non-listening `read` is appropriate. A product that switches brands during a running session would need reactive reads and a clear replacement strategy.

There is also a tradeoff here: required configuration constructors catch omitted image arguments, but Provider resolves widget ancestry at runtime. Mounting a feature without its provider still produces a runtime error. Integration tests cover that separate wiring concern.

## Every feature can be used independently

**Authentication, Profile, and Settings can each be used without a brand package
and without the other features.** From the asset side, the host only needs to
inject the feature's asset contract and any shared UI kit contract its widgets read.
The images can live in a brand package or in that application's own asset directory.

The public entry points currently require:

| Feature | Asset providers | Other host dependencies |
| --- | --- | --- |
| `AuthPage` | `AuthAssets` | `AccountRepository`, `onSignedIn` |
| `ProfilePage` | `ProfileAssets`, `UiKitAsstes` | A signed-in `AccountRepository` |
| `SettingsPage` | `SettingsAssets`, `UiKitAsstes` | A signed-in repository, `onSignOut`, `onAppearanceChanged` |

For example, Profile does not need AuthPage to be present in its widget tree. It
needs a repository with an established session. A standalone demo can sign into
the in-memory repository before mounting the page; a real host supplies its own
session lifecycle. Settings follows the same principle.

Asset injection completes visual configuration, while repositories and callbacks
remain ordinary feature dependencies. The brand is an optional way to organize
files and configurations, rather than a prerequisite for using the feature.

The runnable `auth_demo` proves this for authentication. Its success screen also
uses an avatar, so the host provides `UiKitAsstes` alongside `AuthAssets`, even
though AuthPage itself reads only AuthAssets. Profile and Settings have the same
independent public integration boundaries; the repository does not include separate
standalone applications or standalone end-to-end tests for those two yet.

## Let each app compose its own features

AuroraApp and EmberApp each own a local SessionBloc, their theme, navigation, and
asset scope. Their selected asset configurations are small constants:

```dart
const _assets = AuroraAssets();
const _appName = 'Aurora';
const _tagline = 'A little more possibility.';
const _seedColor = Color(0xFF167D8D);

void main() => runApp(const AuroraApp());
```

Ember chooses EmberAssets and its own presentation values in its application.
The host wiring is intentionally local; the three feature implementations and
UI kit widgets are the reusable parts. A brand package knows nothing about the
app's session, route selection, or root widget.

The full branded-host relationship looks like this:

![Two applications select independent brand implementations of the same feature contracts.](article/images/architecture.png)

*Feature code depends on contracts. Brand adapters connect those contracts to package-owned files. The application installs one brand above navigation.*

## Keep reusable widgets independent of image files

Profile and Settings both display an avatar. The widget lives in `ui_kit`, while
each brand owns the image. A single `AssetRef` is enough; an additional one-image
contract would add an unnecessary layer.

```dart
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    required this.asset,
    this.size = 48,
    this.semanticLabel = 'Profile avatar',
    super.key,
  }) : assert(size > 0);

  final AssetRef asset;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: asset.svg(width: size, height: size, semanticLabel: semanticLabel),
  );
}
```

`UiKitAsstes` exposes `AssetRef get avatar`. Each brand supplies that reference
alongside its logo and empty state. Both features use the same call:

```dart
AvatarWidget(asset: context.read<UiKitAsstes>().avatar, size: 108)
```

![Aurora supplies its brand-owned avatar to the shared widget.](article/images/aurora-profile.jpg)

![Ember supplies its own package-owned avatar to the same widget.](article/images/ember-profile.jpg)

The UI kit ships no image files and has no implicit fallback. A host app using
it separately supplies its own references too. Contract constructors require
non-null values, so omitted configuration is caught by the compiler. Actual file
paths and provider placement are verified by the tests.

Keeping artwork in the selected brand package also gives the bundle a clear
owner. There is no unused UI kit avatar included when an application chooses a
different image. This is explicit dependency and file ownership, not per-image
tree shaking.

## Use the UI kit without a brand

The repository also includes `ui_kit_demo`, a plain application whose only runtime
dependencies are Flutter and `ui_kit`. It does not import either brand, any feature,
or the mocked domain package.

It owns three original SVGs in its application asset directory and supplies an
ordinary configuration:

```dart
const uiKitDemoAssets = UiKitAsstes(
  avatar: AssetRef(path: 'assets/avatar.svg'),
  logo: AssetRef(path: 'assets/logo.svg'),
  emptyState: AssetRef(path: 'assets/empty_state.svg'),
);
```

An omitted `package` refers to the application's root bundle. Package-owned files
still use an explicit package name. The same `AvatarWidget`, `SectionCard`, and
`FeatureHeading` work in both cases. A details dialog and theme switch make this
a small interactive example rather than a static asset inventory.

![A plain application uses the UI kit with its own local images.](article/images/ui-kit-demo.jpg)

Run it with `make run-ui-kit-demo` or its debug configuration. Its tests and release
bundle check verify three application images and no brand artwork. No fallback
or default-image package is needed: the host supplies every required reference.

## Run authentication on its own

A feature package should not require the branded application shell either. The
`auth_demo` app hosts the existing `AuthPage` and its Bloc directly. Its runtime
workspace dependencies are `feature_auth`, `ui_kit`, and `demo_domain`, plus Flutter
and the Provider library. There is no brand, profile feature, or settings
feature in its runtime dependency graph.

The app declares two local auth illustrations and a local avatar image, and provides
the regular auth contract:

```dart
const authDemoAssets = AuthAssets(
  welcomeIllustration: AssetRef(path: 'assets/welcome.svg'),
  errorIllustration: AssetRef(path: 'assets/error.svg'),
);
```

The successful result also displays the shared `AvatarWidget`. The host registers
both contracts above `MaterialApp`:

```dart
MultiProvider(
  providers: [
    Provider<AuthAssets>.value(value: authDemoAssets),
    Provider<UiKitAsstes>.value(value: authDemoUiKitAssets),
  ],
  child: MaterialApp(/* host screens */),
)
```

The signed-in page reads `context.read<UiKitAsstes>().avatar` and supplies that
reference to `AvatarWidget`. It does not forward the avatar through its constructor.
The UI kit configuration reuses the welcome/error files for its logo/empty-state
slots, so the two providers share three host-owned SVGs without copies or defaults.

`AuthPage` still receives an `AccountRepository` and an `onSignedIn` callback.
The standalone host shows the returned mock account and handles sign-out itself;
it does not pull in the profile feature just to display a successful result.

Incorrect credentials show the host's error illustration. Correct credentials
complete the same mocked sign-in flow used by the branded applications. The
optional `AuthPage.description` gives a one-flow host appropriate explanatory text
without changing the original branded screens.

Run `make run-auth-demo` or **Auth Demo (Debug)**. Tests cover local image loading,
invalid credentials, successful sign-in, sign-out, and a small-phone layout. The
release bundle check verifies three host-owned SVGs and no brand artwork, while a
runtime graph check excludes the unrelated application packages.

## Make the example behave like an app

I did not want the repository to stop at three static screens.

Authentication validates the form, shows a loading state, and displays the brand's error illustration for incorrect credentials. A button fills the fictional demo credentials.

After sign-in, Profile loads an in-memory account. Editing the display name and biography updates the screen and adds an activity entry. Settings lets you change notifications, a weekly digest, and dark appearance. Saving applies the appearance preference, and a confirmation dialog handles sign-out.

Both branded apps use the same repository contract and mock implementation. Feature state is managed with Blocs; repositories are constructor-injected. The small standalone hosts handle their own surrounding UI and callbacks. Asset providers only supply visual dependencies.

The mock retains edits until the app restarts. It does not represent secure authentication, persistent storage, or a backend integration. Keeping those concerns small makes the asset boundary easier to inspect.

![Ember supplies a different visual identity to the same settings feature.](article/images/ember-settings.jpg)

## Check the bundle, not just the Dart imports

Moving files into brand packages can remove duplicate storage and give an app a narrower dependency graph. It does not introduce per-image tree shaking.

If a selected dependency declares an asset, do not assume Flutter will omit it because no getter was called. An unused declared illustration can still be bundled.

There is a second detail in a pub workspace: both brands are available to dependency resolution. That alone should not be confused with both brands being runtime dependencies of each app. Flutter tooling has had workspace asset-bundling issues in the past, so I prefer checking the output produced by the actual SDK.

For this example, the check builds each release web app and inspects its asset directory:

```sh
make build-web
make check-bundles
```

For each branded app, the script verifies six own SVGs and no other-app, other-brand, or UI kit images. Each standalone demo contains three host-owned SVGs and no brand artwork. It compares source/bundled bytes, checks exact duplicates, and traverses runtime dependency graphs to exclude unrelated feature/application packages.

That gives us a concrete, limited claim about these web builds. It is not an Android download-size benchmark, and it does not replace checking Android or iOS artifacts with the SDK and build configuration you ship.

## Test the boundary at three levels

The tests answer different questions:

1. Do all eight semantic references resolve to real files, with six distinct physical keys and the correct package owner for the avatar?
2. Can both branded apps complete their three flows, and can the standalone auth host sign in and out with its own providers?
3. Does each release web output contain only its selected brand's or standalone host's artwork?

There is also a small-phone layout smoke test for the sign-in screen. The same journey runs for Aurora and Ember, which makes the shared implementation visible in behavior rather than only in a folder diagram.

Static analysis catches incomplete interface implementations. Asset-loading tests catch broken paths or declarations. Widget tests catch missing providers and integration mistakes. Inspecting the release output catches a different class of packaging problem.

No single check substitutes for the others.

## Adding the next brand

A third brand needs its own package, its files, and mappings into the existing required configurations. Its application selects that package and supplies the theme values.

The authentication, profile, and settings implementations do not change.

A new feature requirement is a different kind of change. Add its getter and required constructor argument together, then update the mappings in every affected branded or standalone host and the relevant asset-loading tests. The compiler catches missing interface implementations and constructor arguments.

For a single small app, this structure may be more machinery than the asset set needs. It becomes useful when features are shared across products and asset ownership is starting to spread across package boundaries.

What I like about this arrangement is that each question has a clear place to be answered:

- What does the screen need? The feature contract.
- Which file should satisfy it? The brand adapter.
- Where does the file live? Its owning package.
- Which brand does this application use? The application entry point.

The interfaces stay small, the feature code stays reusable, and sharing an illustration becomes a mapping decision instead of another copy operation.

## Run the companion example

Clone the [companion repository](https://github.com/andreishemetov/flutter-white-label-assets-example), then run these commands from its root:

```sh
make bootstrap
make gen
make run-aurora
# In a separate terminal:
make run-ember
# Independent package demos:
make run-ui-kit-demo
make run-auth-demo
```

Use `avery@example.com` and `demo1234`, or press **Fill demo account**.

Run `make analyze` and `make test` for the code and flow checks. The repository README explains the package structure and the bundle verification commands.

## References

- [Flutter: Assets and images](https://docs.flutter.dev/ui/assets/assets-and-images)
- [Dart: Pub workspaces](https://dart.dev/tools/pub/workspaces)
- [Flutter: Package dependencies](https://docs.flutter.dev/packages-and-plugins/dependency-management)
- [Flutter issue: Asset bundling in pub workspaces](https://github.com/flutter/flutter/issues/160142)
