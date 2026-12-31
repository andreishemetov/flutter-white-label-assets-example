---
name: add-brand-asset
description: Add a semantic asset getter to a feature or common contract, optionally binding a supplied image to a selected brand with exact-content deduplication.
---

# Add an asset role or brand image

Read the root `AGENTS.md`. Keep a feature requirement separate from its physical
file; adding a getter does not justify placing images inside a feature package.

## Inputs

- `feature`: feature package/path, or `common` for `ui_kit`'s `UiKitAsstes`.
- `name`: semantic lowerCamelCase getter name, such as `securityIllustration`.
- `brand`: optional package/name, such as `brand_aurora` or `aurora`.
- `source`: path to an image supplied by the user. Required for a physical binding
  unless the user names an existing brand asset to reuse. Not needed for a
  contract-only request.

Without `brand`, add only the contract getter and its app inventory entry; do not
copy `source` anywhere or change unrelated brand mappings. Explain that
every brand needs the new required constructor argument and reference to compile.
With `brand`, bind the role for that brand and report other incomplete brands.
Do not silently populate every brand with one brand's artwork.

## Workflow

1. Resolve the real interface and brand package; inspect matching getters before
   writing. If the role already exists, bind/update it rather than duplicating it.
   Use `AssetRef` and export an interface only if it is not already exported.
2. For a new getter, add the corresponding reference to `AppAssetsInventory.all`.
   An existing feature contract already has a provider: do not add another scope.
3. If no brand is selected, stop file work here. Run analysis to surface the actual
   missing implementations, and report contract-only work as incomplete wiring,
   not a successful build. If the user wants compiling apps, obtain the missing
   brand mappings or explicit reuse of an existing image instead of inventing one.
4. For a selected brand, validate the source type and inspect existing artwork.
   Compare file contents within its asset tree using SHA-256, not filenames alone.
   Reuse a matching file instead of making a copy. Identical names with different
   content are not duplicates; preserve existing consumers and choose a distinct
   semantic path. Byte hashes do not prove perceptual equivalence.
5. If new content is needed, copy it once under the brand's appropriate asset
   directory. Keep the supplied original intact unless moving it was requested.
   Update `pubspec.yaml` when the directory or file is not already declared.
6. Regenerate in the owning brand directory, then map its adapter getter through
   the generated accessor and generated package name. Do not edit `*.gen.dart`.
7. Update affected inventory expectations (currently 8 semantic roles / 6 brand-owned SVGs per app). Do not blindly increment file counts: a reused file adds zero files.
   Contract-only or single-brand additions can leave other brands incomplete;
   identify those explicitly rather than weakening checks or claiming success.
8. When mappings are complete, run analysis, affected app tests, rebuild changed
   app bundles, and verify brand isolation and byte identity. Adapt the SVG-only
   bundle check if introducing a different file type; do not claim it covers PNG
   or other formats unchanged. For contract-only work, report which later checks
   are blocked by incomplete adapters.

## Examples

```text
feature=feature_settings
name=securityIllustration
```

This adds `AssetRef get securityIllustration;`, its required constructor argument,
and the app inventory entry. It adds no image files. Both brands need a mapping.

```text
feature=feature_settings
source=/tmp/security.svg
name=securityIllustration
brand=aurora
```

This adds or reuses the Aurora file and passes the reference to `SettingsAssets` in `AuroraAssets.settings`.
For new bytes, a typical destination is `assets/settings/security.svg`; regenerate
before using `AuroraFiles.settings.security.path`. If the source already matches
`assets/common/empty_state.svg`, reference that generated accessor instead and
report zero new physical files. Ember still needs its own mapping for a new role.

To keep every app compiling in one request, supply mappings for all affected brands
or explicitly authorize an appropriate existing shared image for each of them.

Report the contract/property, owning package, file reused or added, duplicate
comparison limits, missing brand implementations, and checks actually performed.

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
