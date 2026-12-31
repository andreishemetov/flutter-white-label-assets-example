---
name: create-brand-assets
description: Create a white-label brand asset package for an application by discovering its feature contracts and mapping package-owned files.
---

# Create a brand asset package

Read the root `AGENTS.md`. Inspect the requested application's dependency graph
and actual composition before choosing the contracts to implement.

## Inputs

- `app`: existing app name or repository-relative path.
- `brand`: neutral brand identifier, such as `solar`.
- `output`: destination package directory, such as `packages/brands/brand_solar`.
- Optional artwork source or mappings supplied by the user. Reuse the app's current
  mappings when migrating; do not manufacture a new brand identity without a request.

Resolve paths from the repository root. Ask for a missing destination or brand if
it cannot be inferred. Do not overwrite an existing package: inspect and update it.
Creating another app is separate scope unless the user also requests it.

## Workflow

1. Read the app's `pubspec.yaml`; follow runtime workspace/path dependencies to
   discover feature contracts, including those reached through `app_shell`.
   Do not treat every workspace member or dev dependency as a runtime requirement.
2. Read the app's composition code. In this example `AppAssets` requires common,
   auth, profile, and settings contracts, even if a particular route is not opened.
   Implement that real contract; do not generate a competing sum interface.
3. Create the brand pubspec with `resolution: workspace`, matching SDK constraints,
   explicit dependencies, asset directories, FlutterGen, and a distinct generated
   root type (for example `SolarFiles`). Follow `brand_aurora/pubspec.yaml`.
4. Inventory source files and their consumers before transfer. Group byte-identical
   files with a hash and map repeated roles to one destination. A hash does not
   identify visually identical images with different encodings. Inspect candidate
   artwork visually when needed; never collapse deliberately different artwork.
5. Copy/move only the material required for this brand and authorized for the task.
   Do not move files out of another brand that still uses them. Remove old source
   files/declarations only after all of their consumers have replacement mappings.
   Keep files under this brand's `assets/` directories, including shared-in-brand art.
6. Run `flutter pub get` after updating workspace membership. Generate accessors
   from the new brand directory with `dart run build_runner build`.
7. Implement `AppAssets` with a public `SolarAssets` root and use existing contract
   constructors with required AssetRef arguments for its getters.
   Wrap generated paths in `AssetRef(path: ..., package: SolarFiles.package)`.
   Do not edit the generated file or erase package ownership.
8. Wire the target app to this brand when requested by the task, updating its
   imports, dependency, and selected assets. Remove an old brand dependency only
   after confirming it is no longer used. Keep other apps on their own brands.
9. Extend verification for the new app/brand and intended inventory. Analyze,
   exercise its existing flows, build its release web output, and inspect that
   output for selected-brand files and absence of unrelated brands. The existing
   bundle script lists Aurora/Ember explicitly and must be extended to cover a
   new brand; a passing unchanged script would not verify Solar.

## Example

```text
app=apps/aurora_app
brand=solar
output=packages/brands/brand_solar
```

For a request to create and wire Solar for the existing Aurora app, the resulting
package has this structure:

```text
packages/brands/brand_solar/
  pubspec.yaml
  assets/common/             # logo + empty state
  assets/auth/               # welcome illustration
  assets/profile/            # avatar
  assets/settings/           # notifications + saved illustrations
  lib/brand_solar.dart
  lib/src/solar_assets.dart
  lib/src/gen/assets.gen.dart
```

`SolarAssets implements AppAssets` exposes separate common/auth/profile/settings
values constructed with their required arguments. Several adapters may reuse `SolarFiles.common.emptyState.path`. The
app imports `brand_solar` and passes `const SolarAssets()` into `DemoApp`; Ember
continues using `brand_ember`. Renaming the app or changing its theme requires that
scope in the request, rather than following automatically from a package name.

Report the destination, discovered contracts, deduplication mappings, app wiring,
and verification limits. Do not claim individual unused images are tree-shaken.

## Required references and reusable widgets

All semantic getters return non-null `AssetRef` values. Keep their constructors'
arguments required. New roles require a getter, required constructor argument,
concrete field, app inventory entry, and an explicit mapping in every brand.
Missing mappings must be reported or completed within the requested scope;
never hide them with an implicit fallback.

`UiKitAsstes.avatar` is an ordinary `AssetRef`, and `AvatarWidget(asset: ...)`
requires it. Both brands own their avatar file; `ui_kit` and feature packages
ship no images or generated image accessors. Do not add default-asset classes,
fallback resolvers, or copies of brand files to those packages.
