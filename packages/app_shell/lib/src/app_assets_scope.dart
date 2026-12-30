import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:ui_kit/ui_kit.dart';

import 'app_assets.dart';

class AppAssetsScope extends StatelessWidget {
  const AppAssetsScope({required this.assets, required this.child, super.key});
  final AppAssets assets;
  final Widget child;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<CommonAssets>.value(value: assets.common),
      Provider<AuthAssets>.value(value: assets.auth),
      Provider<ProfileAssets>.value(value: assets.profile),
      Provider<SettingsAssets>.value(value: assets.settings),
    ],
    child: child,
  );
}
