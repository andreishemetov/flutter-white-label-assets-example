import 'package:brand_aurora/brand_aurora.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:ui_kit/ui_kit.dart';

/// Installs this application's visual dependencies above its navigation tree.
class AuroraAssetsScope extends StatelessWidget {
  const AuroraAssetsScope({required this.child, this.assets = const AuroraAssets(), super.key});

  final Widget child;
  final AuroraAssets assets;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<UiKitAsstes>.value(value: assets.common),
      Provider<AuthAssets>.value(value: assets.auth),
      Provider<ProfileAssets>.value(value: assets.profile),
      Provider<SettingsAssets>.value(value: assets.settings),
    ],
    child: child,
  );
}
