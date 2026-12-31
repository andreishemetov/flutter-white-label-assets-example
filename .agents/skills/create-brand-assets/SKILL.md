---
name: create-brand-assets
description: Create an explicitly requested brand asset package for an app by discovering its actual contracts and preserving its runtime feature boundaries.
---

# Create a brand asset package

Read `AGENTS.md`. Apply this workflow when the user requests a brand package.
A standalone feature host does not need a brand: it can provide contracts directly.

## Inputs

- `app`: existing app name/path.
- `brand`: neutral identifier, for example `solar`.
- `output`: destination, for example `packages/brands/brand_solar`.
- Optional artwork/mappings. Inspect current host assets when migrating them.

Resolve paths from the repository root. Ask for a missing destination/name only
when it cannot be inferred. Update an existing package rather than overwriting it.
Creating another application is separate scope unless the user requests it too.

## Workflow

1. Read the host pubspec and follow runtime dependencies/composition, not every
   workspace member or dev dependency. Inspect its actual Provider reads and any
   shared UI kit contract needed by its screens.
2. Preserve host scope. AuroraAssets and EmberAssets are concrete brand facades
   exposing all four configurations, with no shared base interface. Expose only
   the selected configurations when a host needs fewer contracts. Keep application
   roots, session state, and navigation in the host, never in the brand package.
3. Create the brand pubspec with `resolution: workspace`, matching SDK constraints,
   explicit dependencies, asset declarations, and package-aware FlutterGen output.
   Use `brand_aurora/pubspec.yaml` as the existing configuration example.
4. Inventory source files and consumers before transfer. Group byte-identical
   files by hash and map repeated roles to one destination. Inspect visual
   candidates when needed: hashes do not identify perceptual duplicates.
5. Transfer only required/authorized artwork. Preserve files used by other hosts.
   Remove old sources/declarations only after their consumers have replacements.
   Reusable feature/UI kit packages remain free of physical image files.
6. Update workspace membership, run `flutter pub get`, then generate from the new
   brand directory with `dart run build_runner build`. Do not hand-edit output.
7. Construct the existing required asset configurations using generated references:
   `AssetRef(path: ..., package: SolarFiles.package)`. Keep the actual owner attached.
8. Wire the requested host. Replace old dependencies only after their uses are
   removed; leave unrelated apps on their own configurations and dependencies.
9. Analyze, run affected host tests, build its release web output, and extend
   the bundle/runtime checker for this host and brand. An unchanged checker for
   Aurora/Ember and the current demos does not verify a new Solar brand.

## Detailed example

```text
app=apps/aurora_app
brand=solar
output=packages/brands/brand_solar
```

```text
packages/brands/brand_solar/
  pubspec.yaml
  assets/common/             # logo + empty state
  assets/auth/               # welcome
  assets/profile/            # avatar consumed through UiKitAsstes
  assets/settings/           # notifications + saved
  lib/brand_solar.dart
  lib/src/solar_assets.dart
  lib/src/gen/assets.gen.dart
```

For this three-feature host, `SolarAssets` returns the existing
UiKitAsstes/AuthAssets/ProfileAssets/SettingsAssets value configurations. Several
roles can reuse `SolarFiles.common.emptyState.path`. The host selects SolarAssets;
Ember stays on its own brand. App renaming or new theme values need that task scope.

For `app=apps/auth_demo`, inspect both AuthAssets and UiKitAsstes providers, but do
not pull in ProfileAssets or SettingsAssets just because Aurora uses them. Report the chosen aggregate/configurations, destination, mappings, deduplication,
wiring, and verified output. Do not claim individual unused images are tree-shaken.
