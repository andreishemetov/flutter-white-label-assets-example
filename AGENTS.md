# Agent guide — Flutter white-label assets example

This public example contains two fictional brands (Aurora and Ember), three shared
features, and unbranded `apps/ui_kit_demo` and `apps/auth_demo` applications. Keep instructions, comments, examples, and documentation
in English, using only fictional names and original or user-supplied artwork.

## Architecture

- Branded apps select one brand and supply its theme values to `DemoApp`.
- `ui_kit_demo` depends only on Flutter and `ui_kit`. It supplies its own three
  images and uses shared widgets directly, without feature, app-shell, domain,
  brand, or Provider dependencies. Keep this independence intact.
- `auth_demo` hosts `feature_auth` with `demo_domain`, `ui_kit`, and Provider.
  It provides `AuthAssets` and `UiKitAsstes` above MaterialApp, supplies three
  local images, and handles success/sign-out itself. Do not
  add app-shell, brand, profile-feature, or settings-feature dependencies to it.
- Features own semantic interfaces (`AuthAssets`, `ProfileAssets`, `SettingsAssets`).
  They import `ui_kit` and `demo_domain`, never a brand or another feature.
- `ui_kit` owns `AssetRef`, `UiKitAsstes`, `AvatarWidget`, and shared visual primitives; it owns no image files. `demo_domain`
  owns the repository contract and in-memory mock; preserve the demo's offline flows.
- `app_shell` is application composition. It owns `AppAssets`, its inventory,
  and `AppAssetsScope`; it may import all three features.
- Brand packages own branded images; the standalone app owns its local images.
  Brand packages implement the contracts using their own FlutterGen
  accessors. Keep a package file's owner in `AssetRef`; omit `package` only for
  assets declared by the host application.
- `AppAssetsScope` installs typed providers above `MaterialApp` / navigation.
  Features read their contracts through Provider. Do not introduce a service locator
  or move asset injection into feature constructors without a requested redesign.
- Several semantic getters may reference one physical file. Never copy a file
  merely to give another feature its own path. Different brands may own different art.
- Never hand-edit `*.gen.dart`; regenerate in the owning brand package.
- FlutterGen generates file accessors, not feature contracts or brand adapters.
  Those are Dart source maintained by the agent/developer.
- All `AssetRef` values are explicitly supplied by the app/brand. Contract
  constructors and `AvatarWidget.asset` require non-null references. Do not add
  implicit fallbacks, package artwork, or a resolver for optional defaults.
- Flutter does not remove a declared image based on getter usage. Verify brand
  isolation in built output, and do not infer native download-size savings from web.

## Task workflows

Read only the workflow relevant to the request before changing asset architecture:

| Task | Canonical skill |
| --- | --- |
| Define or migrate a feature's semantic asset contract | [.agents/skills/define-feature-assets/SKILL.md](.agents/skills/define-feature-assets/SKILL.md) |
| Create a concrete brand package for an app | [.agents/skills/create-brand-assets/SKILL.md](.agents/skills/create-brand-assets/SKILL.md) |
| Add an asset role or bind an image to a brand | [.agents/skills/add-brand-asset/SKILL.md](.agents/skills/add-brand-asset/SKILL.md) |

Canonical skills live in `.agents/skills`. Claude and Cursor entry points route
there; edit the canonical workflow instead of maintaining divergent copies.
See [docs/agent-workflows.md](docs/agent-workflows.md) for invocation examples.

## Commands and verification

Run Make commands from the repository root with Flutter 3.41.0 / Dart 3.11.0
(the tested SDK; `.fvmrc`). Use the user's configured SDK if they request an upgrade.

```sh
make bootstrap
make gen
make analyze
make test
make build-web
make check-bundles
```

Generate only an affected brand when possible:

```sh
cd packages/brands/brand_aurora
# Run inside the brand package, not the workspace root:
dart run build_runner build
```

Use the existing app tests for flow and asset wiring changes. Run release web
builds and `make check-bundles` when changing asset declarations or dependencies.
For documentation-only edits, check links and examples; no Flutter rebuild is needed.

Current tests and `scripts/check_bundles.py` encode eight semantic image references
and six physical SVGs per brand. Each bundle contains six own-brand SVGs, no
UI kit image files, and no other-brand files. The standalone app bundles three
application-owned SVGs and no brand images; auth_demo bundles three host-owned SVGs
and only the authentication feature. When the inventory grows, update
these expectations and extend the brand/app list as needed. Preserve meaningful
duplicate, file-loading, and other-brand exclusion checks.

## Change scope

Keep user changes intact. Do not commit, push, publish an article, select a license,
or change repository visibility unless the user asks for that action. Explain what
changed and which checks actually ran; disclose skipped native builds or missing
brand mappings. The article draft is `medium-draft.md` at the repository root.
