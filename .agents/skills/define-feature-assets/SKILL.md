---
name: define-feature-assets
description: Define or migrate semantic asset interfaces for a feature package in this white-label Flutter example.
---

# Define feature asset contracts

Read the root `AGENTS.md`, then inspect the target feature and its current asset
usage. This workflow creates ordinary Dart interfaces; it is not FlutterGen codegen.

## Inputs

- `feature`: package name or repository-relative feature path, such as
  `feature_auth` or `packages/features/feature_auth`.
- Optional `interface`: explicit Dart type name. Follow existing names by default.

If the package is missing, report that rather than creating a feature scaffold.

## Workflow

1. Inspect the feature's public barrel, `pubspec.yaml`, widget asset reads, and
   `src/*_assets.dart`. Reuse an existing interface instead of introducing a rival.
2. Inventory semantic roles from real usage or the user's explicit requirements.
   Prefer `welcomeIllustration` to a file-oriented name such as `welcomeSvg`.
3. Put the interface in `lib/src/<feature>_assets.dart`, returning `AssetRef` from
   `ui_kit`. Export it from the feature barrel. Keep concrete file paths and brand
   imports out of the feature.
4. If migrating existing reads, replace direct file access with the feature's
   Provider contract. Keep behavior and accessibility labels intact. Transfer
   physical files to an owning brand only if that migration is part of the task;
   establish replacement references before removing old files or declarations.
5. For a new contract, add its typed getter to `AppAssets` and its provider to
   `AppAssetsScope`. Add new semantic getters to `AppAssetsInventory.all`.
   Existing contracts do not need another provider registration.
6. Update every affected brand adapter so the normal task leaves compiling apps.
   Use provided artwork or an explicitly suitable existing reference; do not hide
   a missing design decision behind an arbitrary placeholder. If the user requests
   interface-only work, respect that scope and report incomplete implementations.
7. Run static analysis and affected app tests. If files or declarations moved,
   regenerate the owning brand and inspect rebuilt bundles as well.

## Example

```text
feature=feature_auth
interface=AuthAssets
```

The existing contract is the pattern to preserve:

```dart
import 'package:ui_kit/ui_kit.dart';

abstract interface class AuthAssets {
  AssetRef get welcomeIllustration;
  AssetRef get errorIllustration;
}
```

A feature widget reads `context.read<AuthAssets>()`. Aurora's adapter binds the
welcome role to `AuroraFiles.auth.welcome.path`; its error role intentionally reuses
`AuroraFiles.common.emptyState.path`. The interface itself contains neither path.

Report the public contract and changed wiring, missing brand decisions, and the
checks performed. Do not create physical assets merely to populate an interface.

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
