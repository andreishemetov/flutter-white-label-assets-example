---
name: add-brand-asset
description: Add a required semantic asset role or bind supplied artwork to a brand package or standalone app, checking exact-content duplication and the affected host mappings.
---

# Add an asset role or image binding

Read `AGENTS.md`. A feature declares a semantic requirement; a brand package or
host application owns the physical image. Both ownership modes are supported.

## Inputs

- `feature`: package/path, or `common` for UiKitAsstes.
- `name`: semantic lowerCamelCase getter, such as `securityIllustration`.
- `source`: user-supplied file; not needed for contract-only work or explicit reuse
  of an existing asset.
- `brand`: optional physical owner, for example `aurora`.
- `app`: optional standalone owner, for example `apps/auth_demo`.

Use either `brand` or `app` as the file owner. If both are given ambiguously, clarify
which package will own the file. With neither, edit the contract/configuration
only: do not copy source files or silently add mappings to unrelated hosts.

## Workflow

1. Inspect the interface, required constructor, implementation, and real consumers.
   Reuse an existing role instead of introducing a duplicate getter.
2. A new role needs its non-null getter, required public/private constructor arguments,
   concrete field, and affected host mappings. Update test-local asset inventories
   or the standalone host's asset checks. Keep composition in apps.
3. Identify consumers of the changed contract, including standalone apps. Shared
   UiKitAsstes changes can affect all four current hosts. Limit edits to the requested
   scope and report incomplete mappings rather than inventing fallback images.
4. For a chosen owner, compare source bytes with existing artwork using hashes,
   not just filenames. Reuse an exact match; different bytes under the same name
   are not duplicates. Inspect perceptual candidates separately if required.
5. Copy new bytes once into the owner's asset directory and declare them there.
   Preserve the supplied source unless moving it was requested. Do not remove
   an old file until its other consumers have replacement references.
6. For a brand, regenerate in that package and keep its generated package identity
   in AssetRef. For a standalone host, use `AssetRef(path: 'assets/...')` with no
   package; its own pubspec declares that file. Regenerate only if that owner
   already uses FlutterGen, not by adding unnecessary tooling to the host.
7. Update the relevant constructor mapping and Provider value. Keep feature reads
   in Provider; `AvatarWidget` takes the reference read by its page from UiKitAsstes.
   Installing an existing contract does not need an additional wrapper scope.
8. Update semantic/physical inventories and tests. A reused file adds zero files.
   Analyze affected hosts, exercise their asset wiring, and rebuild/check affected
   bundles when declarations or ownership changed. Extend checker coverage for
   new apps, owners, or image formats; it currently verifies SVGs.

## Examples

Contract only:

```text
feature=feature_settings
name=securityIllustration
```

Add the getter and required configuration arguments, with no image file. Report
all consumer configurations that still need a reference before compiling.

Brand binding:

```text
feature=feature_settings
source=/tmp/security.svg
name=securityIllustration
brand=aurora
```

Use/generated accessors in brand_aurora and update AuroraAssets.settings. A new
shared role still needs an explicit mapping in the other affected hosts. Reusing
an existing generated reference is valid; copying its image is unnecessary.

Standalone binding:

```text
feature=common
source=/tmp/avatar.svg
name=avatar
app=apps/auth_demo
```

The avatar role already exists. Bind the host-owned reference in authDemoUiKitAssets
and keep Provider<UiKitAsstes> above MaterialApp. AuthPage continues to read its own
AuthAssets; the host success page reads UiKitAsstes for AvatarWidget. No brand,
shared composition package, new role, or unrelated feature is needed.

Report the semantic role, owner, reused/new file, affected mappings, provider wiring,
deduplication limits, and checks performed. Required assets have no implicit defaults.
