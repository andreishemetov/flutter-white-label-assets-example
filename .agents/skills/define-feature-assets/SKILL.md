---
name: define-feature-assets
description: Define or migrate semantic asset interfaces for a reusable Flutter feature, including its required value configuration and host-specific Provider wiring.
---

# Define feature asset contracts

Read the root `AGENTS.md`, especially its host-requirements table. This workflow
edits Dart contracts/configurations, not FlutterGen-generated code.

## Inputs

- `feature`: existing package name/path, such as `feature_auth`.
- Optional `interface`: follow existing public names unless explicitly changed.
- Optional `app`: a host whose integration is included in the requested work.

Inspect an existing package rather than creating a feature scaffold implicitly.

## Workflow

1. Read the feature barrel, pubspec, current `*_assets.dart`, and actual widget
   reads. Inventory semantic roles rather than file-oriented names.
2. Reuse an existing contract. Its getters return non-null `AssetRef` values.
   Add required arguments to its const public factory, matching required fields
   to the private immutable implementation. Export the contract from the barrel.
3. Keep paths, generated references, and physical images out of the feature.
   A brand or standalone host chooses those. Widgets consume the feature contract
   through Provider and shared `UiKitAsstes` when their UI kit components need it.
4. Identify every affected constructor call/mapping. Update the requested hosts
   and report any intentionally incomplete interface-only work. Do not invent
   images or fallbacks to conceal missing visual decisions.
5. Wire only contracts the target host consumes in its own app-local
   Provider/MultiProvider above MaterialApp. Update test-local asset inventories
   or standalone asset checks as needed. Do not introduce a shared
   composition package, a universal aggregate, a brand, or unrelated features.
6. Preserve ordinary constructor dependencies and callbacks. Assets do not provide
   repository state: Profile and Settings need a signed-in repository in this demo.
7. Analyze and run affected integration tests. If files/declarations move, regenerate
   only an owner that uses FlutterGen and inspect the rebuilt affected bundles.

## Example: the existing AuthAssets pattern

```text
feature=feature_auth
interface=AuthAssets
```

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

Aurora maps these roles to its generated package references. `auth_demo` maps the
same contract to application-local files and provides it without another application or a brand. It also provides UiKitAsstes because its separate success page uses an avatar.
The AuthPage itself reads only AuthAssets. Report changed contracts, affected host
mappings, provider wiring, and checks actually performed.
