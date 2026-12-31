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
copy `source` anywhere or change unrelated brand mappings. Explain that existing
concrete implementations will require this getter before the app can compile.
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
   brand mappings or a user-approved shared fallback instead of inventing one.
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
7. Update affected inventory expectations (currently 8 roles / 6 SVG files per
   brand). Do not blindly increment file counts: a reused file adds zero files.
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

This adds `AssetRef get securityIllustration;` to `SettingsAssets` and the app
inventory. It adds no image files. Both brand adapters need a later mapping.

```text
feature=feature_settings
source=/tmp/security.svg
name=securityIllustration
brand=aurora
```

This adds or reuses the Aurora file and maps the getter in `_AuroraSettingsAssets`.
For new bytes, a typical destination is `assets/settings/security.svg`; regenerate
before using `AuroraFiles.settings.security.path`. If the source already matches
`assets/common/empty_state.svg`, reference that generated accessor instead and
report zero new physical files. Ember still needs its own mapping for a new role.

To keep every app compiling in one request, supply mappings for all affected brands
or explicitly authorize an appropriate existing shared image for each of them.

Report the contract/property, owning package, file reused or added, duplicate
comparison limits, missing brand implementations, and checks actually performed.
