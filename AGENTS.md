# Agent guide — Flutter white-label assets example

This public example has two fictional brands (Aurora and Ember), three reusable
features, and two unbranded hosts (`ui_kit_demo` and `auth_demo`). Keep instructions,
comments, examples, and documentation in English. Use fictional names and original
or user-supplied artwork, with no employer identifiers or private project references.

## Architecture and independent features

- Every feature can be hosted independently of a brand package and of the other
  features. A host supplies the asset contracts its screens/components actually
  read, plus the ordinary repository, session state, and callbacks they require.
- Features import `ui_kit` and `demo_domain`, never a brand or another feature.
  They own semantic asset interfaces with required constructor arguments and
  private immutable value implementations; they ship no image files.
- `ui_kit` owns `AssetRef`, `UiKitAsstes`, `AvatarWidget`, and visual primitives.
  It ships no images. `AvatarWidget` takes a required `AssetRef` directly; pages
  using it read the app-provided `UiKitAsstes.avatar` when appropriate.
- Each branded app owns its root widget, SessionBloc, navigation, theme, and
  app-local AuroraAssetsScope/EmberAssetsScope wrapping MultiProvider. Application
  composition belongs under `apps/`, with no shared
  composition package or base asset aggregate. AuroraAssets/EmberAssets expose
  typed feature/UI kit configurations directly. Verification inventories belong in
  tests rather than the production brand API.
- A brand package owns its images and maps generated, package-aware references
  into the existing contracts. A standalone app may own its images instead:
  omit `AssetRef.package` only for files declared in the host app's pubspec.
- Each host groups its relevant providers above MaterialApp/navigation. The branded
  scopes live in their respective app's `lib/src/` and contain registration only. Keep
  assets out of service locators and preserve the existing Provider integration.
- All references are explicit and non-null. No default-asset classes, implicit
  fallback images, or optional-default resolver belong in these packages.
- Required constructors catch omitted configuration arguments at compile time;
  missing providers or declared files still require runtime checks.
- Several semantic roles may reuse the same physical file. Do not copy a file
  just to give another consumer a different path. Flutter does not remove a
  declared image based on getter usage: verify the actual built asset bundle.
- Do not hand-edit `*.gen.dart`. Run code generation in its owning brand package.
  FlutterGen generates file accessors; feature contracts and mappings are ordinary
  Dart source. Standalone apps currently use explicit application-local paths.

### Host requirements

| Feature entry point | Asset providers read by its UI | Other host inputs |
| --- | --- | --- |
| `AuthPage` | `AuthAssets` | `AccountRepository`, `onSignedIn` |
| `ProfilePage` | `ProfileAssets`, `UiKitAsstes` | `AccountRepository` with a signed-in session |
| `SettingsPage` | `SettingsAssets`, `UiKitAsstes` | Signed-in `AccountRepository`, `onSignOut`, `onAppearanceChanged` |

`AuthPage` itself reads only `AuthAssets`. The separate success page in `auth_demo`
uses `AvatarWidget`, so that host also provides `UiKitAsstes`. Injecting assets
completes visual configuration; it does not create the repository/session/callbacks.
With `MockAccountRepository`, sign in before mounting Profile or Settings.

## Demonstration apps

- `aurora_app` and `ember_app` use their own brand and all three features.
- `ui_kit_demo` depends only on Flutter and `ui_kit`, owns three SVGs, and passes
  references directly to shared widgets. It needs no Provider, brand, domain,
  feature dependency.
- `auth_demo` hosts `feature_auth` with `demo_domain`, `ui_kit`, and Provider.
  It registers `AuthAssets` and `UiKitAsstes` together above MaterialApp, owns
  three SVGs, and reads its success-page avatar from `context.read<UiKitAsstes>()`.
  Its logo/empty-state roles reuse the auth illustrations. Preserve its independence
  from brands, profile feature, and settings feature.

## Task workflows

Read only the matching canonical workflow before asset architecture changes:

| Task | Skill |
| --- | --- |
| Define/migrate a feature contract | [.agents/skills/define-feature-assets/SKILL.md](.agents/skills/define-feature-assets/SKILL.md) |
| Explicitly create a brand package | [.agents/skills/create-brand-assets/SKILL.md](.agents/skills/create-brand-assets/SKILL.md) |
| Add/bind an image or semantic role | [.agents/skills/add-brand-asset/SKILL.md](.agents/skills/add-brand-asset/SKILL.md) |

The full workflows live in `.agents/skills`. Claude/Cursor entry points route
there. Edit canonical instructions rather than divergent copies. Usage examples
are in [docs/agent-workflows.md](docs/agent-workflows.md).

## Commands and verification

Run Make commands from the repository root with the tested Flutter 3.41.0 /
Dart 3.11.0 SDK (`.fvmrc`), unless the user requests an upgrade:

```sh
make bootstrap
make gen
make analyze
make test
make build-web
make check-bundles
```

Generate only an affected owner when possible, for example:

```sh
cd packages/brands/brand_aurora
dart run build_runner build
```

Use affected app tests for wiring/behavior changes. Rebuild affected release web
outputs when asset declarations or runtime dependencies change. Documentation-only
edits need link, metadata, and source-example checks, not a Flutter rebuild.

The bundle checker currently covers six SVGs per branded app and three own SVGs
per standalone app. Each excludes unrelated app/brand images; reusable packages
contain none. Runtime graph checks verify the standalone dependency boundaries.
When adding roles, files, apps, or brands, update the relevant inventory and checker
coverage while preserving meaningful file-loading, deduplication, and isolation checks.

## Change scope

Preserve user changes. Do not commit, push, publish an article, select a license,
or change visibility unless requested. Report checks actually performed and any
limits; do not infer native download-size savings from web results. The English
article draft is `medium-draft.md` at the repository root.
