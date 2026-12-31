# Agent guide — Flutter white-label assets example

This standalone public example contains two fictional brands (Aurora and Ember)
and three shared features. Keep instructions, comments, examples, and documentation
in English, using only fictional names and original or user-supplied artwork.

## Architecture

- Apps select one brand and supply its theme values to `DemoApp`.
- Features own semantic interfaces (`AuthAssets`, `ProfileAssets`, `SettingsAssets`).
  They import `ui_kit` and `demo_domain`, never a brand or another feature.
- `ui_kit` owns `AssetRef`, `UiKitAsstes`, and small shared widgets. `demo_domain`
  owns the repository contract and in-memory mock; preserve the demo's offline flows.
- `app_shell` is application composition. It owns `AppAssets`, its inventory,
  and `AppAssetsScope`; it may import all three features.
- Brand packages own files and implement the contracts using their own FlutterGen
  accessors. Keep a file's package identity in `AssetRef`.
- `AppAssetsScope` installs typed providers above `MaterialApp` / navigation.
  Features read their contracts through Provider. Do not introduce a service locator
  or move asset injection into feature constructors without a requested redesign.
- Several semantic getters may reference one physical file. Never copy a file
  merely to give another feature its own path. Different brands may own different art.
- Never hand-edit `*.gen.dart`; regenerate in the owning brand package.
- FlutterGen generates file accessors, not feature contracts or brand adapters.
  Those are Dart source maintained by the agent/developer.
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

Current tests and `scripts/check_bundles.py` encode this demo's baseline: eight
semantic roles and six physical SVGs per brand, for Aurora and Ember. When the
inventory grows, update those expectations to the intended new inventory and
extend the brand/app list as needed. Preserve meaningful duplicate, file-loading,
and other-brand exclusion checks rather than deleting assertions to make them pass.

## Change scope

Keep user changes intact. Do not commit, push, publish an article, select a license,
or change repository visibility unless the user asks for that action. Explain what
changed and which checks actually ran; disclose skipped native builds or missing
brand mappings. The article draft is `medium-draft.md` at the repository root.
